// Modified by Ajwwk for Wside LLH's Halloween.
package states.menus;

#if desktop
import util.Discord.DiscordClient;
#end
import data.ClientPrefs;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.input.keyboard.FlxKey;
import flixel.util.FlxColor;
import states.editors.MasterEditorMenu;
import states.options.OptionsState;

class MainMenuState extends MusicBeatState
{
	public static var curSelected:Int = 0;

	static final OPTIONS = ['freeplay', 'gallery', 'options', 'credits'];
	var buttons:Array<FlxSprite> = [];
	var pointer:FlxSprite;
	var leaving:Bool = false;
	#if desktop
	var debugKeys:Array<FlxKey>;
	#end

	override function create()
	{
		#if desktop
		DiscordClient.changePresence("In the Menus", null);
		debugKeys = ClientPrefs.copyKey(ClientPrefs.keyBinds.get('debug_1'));
		#end
		if (FlxG.sound.music == null || !FlxG.sound.music.playing)
			WSidesMenu.playMusic();

		add(WSidesMenu.art('room', 0, 0, FlxG.width));

		var welcome = new FlxSprite(338, 79).makeGraphic(405, 112, 0xFFF1FAFF);
		add(welcome);
		add(new FlxSprite(338, 79).makeGraphic(8, 112, 0xFF4C78FF));
		add(WSidesMenu.label(367, 91, 355, 'Happy holidays!', 34, 0xFF152659));
		add(WSidesMenu.label(368, 139, 355, 'Welcome to W Sides', 23, 0xFF294673));
		add(WSidesMenu.label(12, FlxG.height - 35, 760, "Psych Engine v0.6.1 - Wside LLH'S Halloween", 24, 0xFFF1FAFF));

		for (i in 0...OPTIONS.length)
		{
			var button = WSidesMenu.art('button-' + OPTIONS[i], FlxG.width - 606, 304 + i * 88, 606);
			buttons.push(button);
			add(button);
		}

		pointer = new FlxSprite(648, 0).makeGraphic(15, 15, 0xFF7EBBFF);
		pointer.angle = 45;
		add(pointer);
		select(curSelected);
		#if mobile
		FlxG.mouse.visible = false;
		addTouchMenu();
		#else
		FlxG.mouse.visible = true;
		#end
		super.create();
	}

	override function update(elapsed:Float)
	{
		if (!leaving)
		{
			if (controls.BACK)
			{
				leaving = true;
				WSidesMenu.click(0.5, 0.8);
				MusicBeatState.switchState(new TitleState());
			}
			else if (controls.ACCEPT)
				accept();
			else if (controls.UI_UP_P || controls.UI_DOWN_P)
			{
				select(curSelected + (controls.UI_UP_P ? -1 : 1));
				WSidesMenu.click(0.36, 1.25);
			}
			#if mobile
			else if (touchMenu.tap && !leaving)
				clickButton(touchMenu.x, touchMenu.y);
			#else
			else if (FlxG.mouse.justPressed)
				clickButton(FlxG.mouse.x, FlxG.mouse.y);
			#end

			#if desktop
			if (!leaving && FlxG.keys.anyJustPressed(debugKeys))
			{
				leaving = true;
				MusicBeatState.switchState(new MasterEditorMenu());
			}
			#end
		}
		super.update(elapsed);
	}

	function clickButton(x:Float, y:Float):Void
	{
		for (i in 0...buttons.length)
		{
			var button = buttons[i];
			if (x >= button.x && x < button.x + button.width && y >= button.y && y < button.y + button.height)
			{
				select(i);
				accept();
				return;
			}
		}
	}

	function select(index:Int):Void
	{
		curSelected = (index + OPTIONS.length) % OPTIONS.length;
		for (i in 0...buttons.length)
			buttons[i].color = i == curSelected ? 0xFF85BEFF : FlxColor.WHITE;

		var button = buttons[curSelected];
		pointer.y = button.y + (button.height - pointer.height) / 2;
	}

	function accept():Void
	{
		leaving = true;
		WSidesMenu.click(0.75);
		switch (OPTIONS[curSelected])
		{
			case 'freeplay':
				MusicBeatState.switchState(new FreeplayState());
			case 'gallery':
				MusicBeatState.switchState(new WSidesGalleryState());
			case 'options':
				LoadingState.loadAndSwitchState(new OptionsState());
			case 'credits':
				MusicBeatState.switchState(new CreditsState());
		}
	}

	override function destroy()
	{
		FlxG.mouse.visible = false;
		super.destroy();
	}
}
