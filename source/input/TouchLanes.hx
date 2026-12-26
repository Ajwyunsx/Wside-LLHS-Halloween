package input;

#if mobile
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import haxe.ds.IntMap;

class TouchLanes extends FlxGroup
{
	static final LANE_COLORS:Array<FlxColor> = [0xFFAB60C9, 0xFF2591C2, 0xFF328553, 0xFFC94D62];
	static inline var IDLE_ALPHA = 0.085;
	static inline var PRESSED_ALPHA = 0.22;

	var backButton:TouchButton;
	var laneOverlays:Array<FlxSprite> = [];
	final point = new FlxPoint();
	final touchCamera:FlxCamera;
	final fingers = new IntMap<Bool>();
	var laneWidth:Float;
	var pendingReleases:Int = 0;
	public var held(default, null):Int = 0;
	public var justPressed(default, null):Int = 0;
	public var justReleased(default, null):Int = 0;
	public var pausePressed(default, null):Bool = false;

	public function new(camera:FlxCamera)
	{
		super();
		touchCamera = camera;
		cameras = [camera];
		laneWidth = FlxG.width / 4;
		for (lane in 0...4)
		{
			var left = Std.int(lane * laneWidth);
			var right = Std.int((lane + 1) * laneWidth);
			var overlay = new FlxSprite(left + 1, 0).makeGraphic(1, 1, FlxColor.WHITE);
			overlay.setGraphicSize(right - left - 2, FlxG.height);
			overlay.updateHitbox();
			overlay.scrollFactor.set();
			overlay.color = LANE_COLORS[lane];
			overlay.alpha = IDLE_ALPHA;
			laneOverlays.push(overlay);
			add(overlay);
		}
		backButton = new TouchButton(FlxG.width - 116, 12, 102, 55, 'Back', 24);
		add(backButton);
	}

	public function readInput(allowPause:Bool, allowNotes:Bool):Void
	{
		visible = allowPause || allowNotes;
		backButton.visible = allowPause;
		if (!allowNotes)
			fingers.clear();
		var nextHeld = 0;
		pausePressed = false;
		for (touch in FlxG.touches.list)
		{
			var id = touch.touchPointID;
			if (!touch.pressed)
			{
				fingers.remove(id);
				continue;
			}

			touch.getScreenPosition(touchCamera, point);
			if (touch.justPressed)
			{
				fingers.remove(id);
				if (allowPause && backButton.containsPoint(point.x, point.y))
					pausePressed = true;
				else if (allowNotes)
					fingers.set(id, true);
			}
			if (allowNotes && fingers.exists(id) && point.x >= 0 && point.x < FlxG.width && point.y >= 0 && point.y < FlxG.height)
				nextHeld |= 1 << Std.int(point.x / laneWidth);
		}

		justPressed = nextHeld & ~held;
		justReleased = (held & ~nextHeld) | (pendingReleases & ~nextHeld);
		pendingReleases = 0;
		held = nextHeld;
		for (lane in 0...laneOverlays.length)
		{
			var overlay = laneOverlays[lane];
			overlay.visible = allowNotes;
			overlay.alpha = (held & (1 << lane)) != 0 ? PRESSED_ALPHA : IDLE_ALPHA;
		}
	}

	public function clearInput():Void
	{
		fingers.clear();
		pendingReleases |= held;
		held = justPressed = justReleased = 0;
		pausePressed = false;
		for (overlay in laneOverlays)
			overlay.alpha = IDLE_ALPHA;
	}
}
#end
