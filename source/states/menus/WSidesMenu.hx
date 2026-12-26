package states.menus;

import data.Paths;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class WSidesMenu
{
	public static function art(name:String, x:Float, y:Float, width:Int):FlxSprite
	{
		var sprite = new FlxSprite(x, y).loadGraphic(Paths.image('w-sides-menu/' + name, 'preload'));
		sprite.setGraphicSize(width);
		sprite.updateHitbox();
		sprite.antialiasing = false;
		sprite.scrollFactor.set();
		return sprite;
	}

	public static function label(x:Float, y:Float, width:Float, text:String, size:Int, color:FlxColor = FlxColor.WHITE):FlxText
	{
		var label = new FlxText(x, y, width, text);
		label.setFormat(Paths.font('liberbold.ttf'), size, color);
		label.scrollFactor.set();
		return label;
	}

	public static function addGalleryBackdrop(state:FlxState):Void
	{
		state.add(art('freeplay-room', 0, 0, FlxG.width));
		var shade = new FlxSprite().makeGraphic(1, 1, 0x92141B2C);
		shade.setGraphicSize(FlxG.width, FlxG.height);
		shade.updateHitbox();
		shade.scrollFactor.set();
		state.add(shade);
	}

	public static function click(volume:Float, pitch:Float = 1):Void
	{
		var sound = FlxG.sound.play(Paths.sound('hitsound', 'preload'), volume);
		if (sound != null)
			sound.pitch = pitch;
	}

	public static function playMusic():Void
	{
		FlxG.sound.playMusic(Paths.music('freakyMenu', 'preload'), 0.7);
	}
}
