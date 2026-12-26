package input;

#if mobile
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.math.FlxPoint;

class TouchMenu extends FlxGroup
{
	public static var current:TouchMenu;
	public var backPressed(default, null):Bool = false;
	public var tap(default, null):Bool = false;
	public var longPress(default, null):Bool = false;
	public var swipeX(default, null):Float = 0;
	public var swipeY(default, null):Float = 0;
	public var x(default, null):Float = 0;
	public var y(default, null):Float = 0;

	final backButton:TouchButton;
	final touchCamera:FlxCamera;
	final point = new FlxPoint();
	var finger:Null<Int>;
	var startedAt:Int;
	var startedOnBack:Bool;
	var moved:Bool;
	var ready:Bool = false;

	public function new(?camera:FlxCamera, drawBack:Bool = true)
	{
		super();
		touchCamera = camera == null ? FlxG.camera : camera;
		cameras = [touchCamera];
		backButton = drawBack ? new TouchButton(FlxG.width - 116, FlxG.height - 68, 102, 55, 'Back', 24) : null;
		if (backButton != null)
			add(backButton);
	}

	public function readInput():Void
	{
		backPressed = tap = longPress = false;
		swipeX = swipeY = 0;
		if (!ready)
		{
			ready = true;
			return;
		}
		for (touch in FlxG.touches.list)
		{
			if (finger == null && touch.justPressed)
			{
				finger = touch.touchPointID;
				touch.getScreenPosition(touchCamera, point);
				x = point.x;
				y = point.y;
				startedAt = FlxG.game.ticks;
				startedOnBack = backButton != null && backButton.containsPoint(x, y);
				moved = false;
			}
			if (finger != touch.touchPointID)
				continue;

			touch.getScreenPosition(touchCamera, point);
			var dx = point.x - x;
			var dy = point.y - y;
			var distance = Math.max(Math.abs(dx), Math.abs(dy));
			moved = moved || distance >= 22;
			var overBack = startedOnBack && backButton.containsPoint(point.x, point.y);
			if (backButton != null)
				backButton.highlight(overBack && touch.pressed);
			if (touch.justReleased)
			{
				finger = null;
				if (startedOnBack)
					backPressed = overBack;
				else if (distance >= 36)
				{
					if (Math.abs(dx) >= Math.abs(dy))
						swipeX = dx;
					else
						swipeY = dy;
				}
				else if (!moved)
				{
					longPress = FlxG.game.ticks - startedAt >= 500;
					tap = !longPress;
				}
			}
			return;
		}
		// The touch manager can discard active points when the app loses focus.
		finger = null;
		if (backButton != null)
			backButton.highlight(false);
	}

	public function startedOn(sprite:FlxSprite, padding:Float = 0):Bool
		return x >= sprite.x - padding && x < sprite.x + sprite.width + padding
			&& y >= sprite.y - padding && y < sprite.y + sprite.height + padding;

	public function clearInput():Void
	{
		finger = null;
		ready = false;
		backPressed = tap = longPress = false;
		swipeX = swipeY = 0;
		if (backButton != null)
			backButton.highlight(false);
	}

	override function destroy()
	{
		if (current == this)
			current = null;
		super.destroy();
	}
}
#end
