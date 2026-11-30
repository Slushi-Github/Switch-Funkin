package slushi.nx;

#if (switch && VIDEOS_ALLOWED)
import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;
import flixel.util.FlxColor;
import lime.media.VideoFrame;
import lime.media.VideoFrameFormat;
import lime.media.VideoSource;
import openfl.display.BitmapData;
import openfl.geom.Rectangle;
import openfl.utils.ByteArray;
import openfl.utils.Endian;

/**
	Video sprite for Nintendo Switch, built on Lime's `VideoSource` API (the
	one the SimpleVideo sample uses) instead of HxSwitchVideo/MPV.

	Each decoded frame arrives as ARGB bytes and is copied into a `BitmapData`
	that Flixel draws like any other graphic. The sound goes through Lime's
	normal audio path, so there is no extra native library to link and nothing
	to release besides the source itself.
**/
class SwitchVideo extends FlxSprite
{
	public var onEndReached:Void->Void = null;
	public var onFormatSetup:Void->Void = null;

	/**
		Kept for compatibility with the MPV sprite, whose `bitmap.rate` is how
		PlayState changes the playback speed. Only `rate` is used here.
	**/
	public var bitmap(default, null):SwitchVideoBitmap;

	private var _source:VideoSource;
	private var _videoFrame:VideoFrame;
	private var _bitmapData:BitmapData;
	private var _videoRect:Rectangle;
	private var _ownGraphic:FlxGraphic = null;
	private var _looping:Bool = false;
	private var _volume:Float = 1;
	private var _rate:Float = 1;
	private var _playRequested:Bool = false;
	private var _disposed:Bool = false;
	private var _ended:Bool = false;
	private var _formatReady:Bool = false;
	private var _loadToken:Int = 0;
	private var _completeHandler:Void->Void;
	private var _errorHandler:String->Void;

	public function new()
	{
		super();
		_videoFrame = new VideoFrame();
		_completeHandler = onVideoComplete;
		_errorHandler = onVideoError;
		bitmap = new SwitchVideoBitmap(this);

		// A sprite without a frame makes Flixel load its own placeholder
		// (`flixel/images/logo/default.png`) on the first draw. That graphic
		// is cached and shared, and it must never be destroyed by us, so the
		// video sprite gets a transparent frame of its own from the start.
		resetGraphic();
	}

	/**
		Opens `path` and starts playing it. `options` is kept for compatibility
		with the MPV sprite: `input-repeat=65545` means loop forever.
	**/
	public function load(path:String, ?options:Array<String>):Bool
	{
		if (path == null || path == "")
			return false;

		disposeSource();

		// Keep the sprite drawable while the new video loads, without letting
		// Flixel fall back to its own logo graphic.
		resetGraphic();

		_disposed = false;
		_ended = false;
		_formatReady = false;
		_playRequested = false;

		if (options != null && options.indexOf('input-repeat=65545') != -1)
			_looping = true;

		final token = ++_loadToken;

		VideoSource.loadFromFile(path, VideoFrameFormat.ARGB).onComplete(function(source)
		{
			if (token != _loadToken || _disposed)
			{
				source.dispose();
				return;
			}

			_source = source;
			_source.loops = _looping ? 65545 : 0;
			_source.gain = _volume;
			_source.rate = _rate;
			_source.onComplete.add(_completeHandler);
			_source.onError.add(_errorHandler);

			// `playOnLoad` in PlayState decides whether `play()` is called, so
			// only start here when it already asked for playback.
			if (_playRequested)
				_source.play();
		}).onError(function(message)
		{
			#if debug
			SlDebug.log('SwitchVideo: could not open "$path": $message', ERROR);
			#end
		});

		return true;
	}

	public function setLooping(value:Bool):Void
	{
		_looping = value;
		if (_source != null)
			_source.loops = value ? 65545 : 0;
	}

	public function setVolume(value:Float):Void
	{
		value = Math.max(0, Math.min(1, value));

		if (value == _volume)
			return;

		_volume = value;
		if (_source != null)
			_source.gain = value;
	}

	/**
		Playback speed. `1` is normal speed, `2` plays twice as fast.
	**/
	public function setRate(value:Float):Void
	{
		if (value <= 0)
			value = 1;

		_rate = value;
		if (_source != null)
			_source.rate = value;
	}

	public function play():Void
	{
		_playRequested = true;

		if (_source != null && !_disposed)
		{
			_ended = false;
			_source.play();
		}
	}

	public function pause():Void
	{
		_playRequested = false;

		if (_source != null && !_disposed)
			_source.pause();
	}

	public function resume():Void
	{
		play();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (_source == null || _disposed || _ended)
			return;

		if (_source.readFrame(_videoFrame))
			uploadFrame();
	}

	override public function destroy():Void
	{
		disposeSource();
		super.destroy();
	}

	private function uploadFrame():Void
	{
		final width = _videoFrame.width;
		final height = _videoFrame.height;

		if (width <= 0 || height <= 0 || _videoFrame.data == null)
			return;

		final firstFrame = (_bitmapData == null);
		final sizeChanged = firstFrame || _bitmapData.width != width || _bitmapData.height != height;

		if (sizeChanged)
		{
			_bitmapData = new BitmapData(width, height, true, 0x00000000);
			_videoRect = new Rectangle(0, 0, width, height);
			_formatReady = false;

			// Only the graphic this sprite created is ours to destroy; the
			// placeholder Flixel may have loaded belongs to its bitmap cache.
			replaceGraphic(_bitmapData);

			if (firstFrame)
			{
				setGraphicSize(width, height);
				updateHitbox();
			}
		}

		// `ARGB` is exactly the big-endian byte order BitmapData.setPixels reads
		final pixels = ByteArray.fromBytes(_videoFrame.data.toBytes());
		pixels.endian = Endian.BIG_ENDIAN;

		_bitmapData.lock();
		_bitmapData.setPixels(_videoRect, pixels);
		_bitmapData.unlock();

		if (!sizeChanged)
		{
			// Same bitmap, new pixels: invalidate the graphic so it uploads again
			graphic.bitmap = _bitmapData;
			dirty = true;
		}

		if (!_formatReady)
		{
			_formatReady = true;
			if (onFormatSetup != null)
				onFormatSetup();
		}
	}

	private function onVideoComplete():Void
	{
		if (_disposed || _ended)
			return;

		_ended = true;
		if (onEndReached != null)
			onEndReached();
	}

	private function onVideoError(message:String):Void
	{
		#if debug
		SlDebug.log('SwitchVideo: playback error: $message', ERROR);
		#end
	}

	private function disposeSource():Void
	{
		_disposed = true;
		_loadToken++;

		if (_source != null)
		{
			_source.onComplete.remove(_completeHandler);
			_source.onError.remove(_errorHandler);
			_source.dispose();
			_source = null;
		}

		releaseGraphic();

		_bitmapData = null;
		_formatReady = false;
	}

	/**
		Swaps the sprite to a new graphic created by this class. The old one is
		released through Flixel's setters first, so its use count and the
		bitmap cache stay consistent; `destroy()` on a cached graphic is never
		called directly.
	**/
	private function replaceGraphic(bitmapData:BitmapData):Void
	{
		releaseGraphic();

		loadGraphic(FlxGraphic.fromBitmapData(bitmapData, false, null, false));
		_ownGraphic = graphic;
	}

	/**
		Transparent 1x1 frame, used while no video frame is available. Same
		approach as HxSwitchVideo: a sprite with a valid frame never reaches
		`FlxSprite.checkEmptyFrame`, which is what loads Flixel's own logo.
		The graphic returned by `makeGraphic` belongs to the bitmap cache, so
		it is not tracked as ours and is never destroyed here.
	**/
	private function resetGraphic():Void
	{
		releaseGraphic();
		makeGraphic(1, 1, FlxColor.TRANSPARENT);
	}

	private function releaseGraphic():Void
	{
		if (_ownGraphic == null)
			return;

		// `frames = null` clears `_frame` and `graphic` through Flixel's
		// setters, so the use count is decremented correctly.
		if (graphic == _ownGraphic)
			frames = null;

		_ownGraphic.destroy();
		_ownGraphic = null;
	}
}

/**
	Compatibility shim for `SwitchVideo.bitmap.rate`, which PlayState uses to
	change the speed of mid-song videos.
**/
class SwitchVideoBitmap
{
	public var rate(get, set):Float;

	private var _owner:SwitchVideo;
	private var _rate:Float = 1;

	public function new(owner:SwitchVideo)
	{
		_owner = owner;
	}

	private function get_rate():Float
	{
		return _rate;
	}

	private function set_rate(value:Float):Float
	{
		_rate = value;
		if (_owner != null)
			_owner.setRate(value);
		return _rate;
	}
}
#end
