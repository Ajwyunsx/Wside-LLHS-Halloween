// Modified by Ajwwk for Wside LLH's Halloween.
package states.menus;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.input.keyboard.FlxKey;
import flixel.util.FlxColor;

class TitleState extends MusicBeatState
{
	public static var muteKeys:Array<FlxKey> = [FlxKey.ZERO];
	public static var volumeDownKeys:Array<FlxKey> = [FlxKey.NUMPADMINUS, FlxKey.MINUS];
	public static var volumeUpKeys:Array<FlxKey> = [FlxKey.NUMPADPLUS, FlxKey.PLUS];

	var snow:Array<FlxSprite> = [];
	var entering:Bool = false;

	override function create()
	{
		add(WSidesMenu.art('title', 0, 0, FlxG.width));
		for (i in 0...36)
		{
			var size = FlxG.random.int(2, 5);
			var flake = new FlxSprite(FlxG.random.float(0, FlxG.width), FlxG.random.float(0, 530));
			flake.makeGraphic(size, size, 0xFFD8F5FF);
			flake.alpha = FlxG.random.float(0.22, 0.65);
			flake.velocity.set(FlxG.random.float(-14, -4), FlxG.random.float(15, 34));
			snow.push(flake);
			add(flake);
		}

		if (FlxG.sound.music == null || !FlxG.sound.music.playing)
			WSidesMenu.playMusic();
		super.create();
	}

	override function update(elapsed:Float)
	{
		for (flake in snow)
		{
			if (flake.y > 530)
				flake.y = -flake.height;
			if (flake.x < -flake.width)
				flake.x = FlxG.width;
		}

		var gamepad = FlxG.gamepads.lastActive;
		var start = controls.ACCEPT || FlxG.keys.justPressed.SPACE || FlxG.mouse.justPressed
			|| (gamepad != null && gamepad.justPressed.START);
		#if mobile
		for (touch in FlxG.touches.list)
			start = start || touch.justPressed;
		#end

		if (start && !entering)
		{
			entering = true;
			WSidesMenu.click(0.75);
			MusicBeatState.switchState(new MainMenuState());
		}
		super.update(elapsed);
	}
}
