// Modified by Ajwwk for Wside LLH's Halloween.
package states.options;

#if desktop
import util.Discord.DiscordClient;
#end
import data.ClientPrefs;
import data.Paths;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import states.menus.MainMenuState;
import states.menus.WSidesMenu;

class OptionsState extends MusicBeatState
{
	var options:Array<String> = [
		'Note Colors',
		#if !mobile
		'Controls',
		#end
		'Graphics',
		'Visuals and UI',
		'Gameplay'
	];
	private var grpOptions:FlxTypedGroup<FlxText>;

	private static var curSelected:Int = 0;
	public static var menuBG:FlxSprite;

	function openSelectedSubstate(label:String)
	{
		switch (label)
		{
			case 'Note Colors':
				openSubState(new NotesSubState());
			case 'Controls':
				openSubState(new ControlsSubState());
			case 'Graphics':
				openSubState(new GraphicsSettingsSubState());
			case 'Visuals and UI':
				openSubState(new VisualsUISubState());
			case 'Gameplay':
				openSubState(new GameplaySettingsSubState());
		}
	}

	var selectorLeft:FlxText;
	var selectorRight:FlxText;

	function makeMenuText(label:String):FlxText
	{
		var text = new FlxText(0, 0, 0, label);
		text.setFormat(Paths.font('zhcn.otf'), 64, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
		text.borderSize = 2;
		text.scrollFactor.set();
		return text;
	}

	override function create()
	{
		#if desktop
		DiscordClient.changePresence("Options Menu", null);
		#end

		WSidesMenu.addGalleryBackdrop(this);

		grpOptions = new FlxTypedGroup<FlxText>();
		add(grpOptions);

		for (i in 0...options.length)
		{
			var optionText = makeMenuText(options[i].toUpperCase());
			optionText.screenCenter();
			optionText.y += 100 * (i - (options.length - 1) / 2);
			grpOptions.add(optionText);
		}

		selectorLeft = makeMenuText('>');
		add(selectorLeft);
		selectorRight = makeMenuText('<');
		add(selectorRight);

		changeSelection();
		ClientPrefs.saveSettings();

		#if mobile
		addTouchMenu();
		#end
		super.create();
	}

	override function closeSubState()
	{
		super.closeSubState();
		ClientPrefs.saveSettings();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (controls.UI_UP_P)
		{
			changeSelection(-1);
		}
		if (controls.UI_DOWN_P)
		{
			changeSelection(1);
		}

		if (controls.BACK)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'));
			MusicBeatState.switchState(new MainMenuState());
			return;
		}

		#if mobile
		if (touchMenu.tap)
		{
			for (i in 0...grpOptions.members.length)
			{
				var item = grpOptions.members[i];
				if (touchMenu.startedOn(item, 20))
				{
					changeSelection(i - curSelected);
					openSelectedSubstate(options[i]);
					return;
				}
			}
		}
		#end
		if (controls.ACCEPT)
		{
			openSelectedSubstate(options[curSelected]);
		}
	}

	function changeSelection(change:Int = 0)
	{
		curSelected += change;
		if (curSelected < 0)
			curSelected = options.length - 1;
		if (curSelected >= options.length)
			curSelected = 0;

		for (i in 0...grpOptions.length)
			grpOptions.members[i].alpha = i == curSelected ? 1 : 0.6;

		var selected = grpOptions.members[curSelected];
		selectorLeft.setPosition(selected.x - selectorLeft.width - 16, selected.y + (selected.height - selectorLeft.height) / 2);
		selectorRight.setPosition(selected.x + selected.width + 16, selected.y + (selected.height - selectorRight.height) / 2);
		FlxG.sound.play(Paths.sound('scrollMenu'));
	}
}
