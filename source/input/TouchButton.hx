package input;

#if mobile
import data.Paths;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class TouchButton extends FlxSpriteGroup
{
	var face:FlxSprite;
	var caption:FlxText;
	var buttonWidth:Int;
	var buttonHeight:Int;

	public function new(x:Float, y:Float, width:Int, height:Int, label:String, size:Int, color:FlxColor = 0xFF211A19)
	{
		super(x, y);
		buttonWidth = width;
		buttonHeight = height;
		scrollFactor.set();
		face = new FlxSprite().makeGraphic(1, 1, FlxColor.WHITE);
		face.setGraphicSize(width, height);
		face.updateHitbox();
		face.color = color;
		face.alpha = 0.84;
		add(face);
		caption = new FlxText(0, 0, width, label);
		caption.setFormat(Paths.font('liberbold.ttf'), size, FlxColor.WHITE, CENTER, OUTLINE, 0xFF101A2C);
		caption.y = (height - caption.height) / 2;
		add(caption);
	}

	public function containsPoint(px:Float, py:Float):Bool
		return px >= x && px < x + buttonWidth && py >= y && py < y + buttonHeight;

	public function highlight(down:Bool):Void
		face.alpha = down ? 1 : 0.84;
}
#end
