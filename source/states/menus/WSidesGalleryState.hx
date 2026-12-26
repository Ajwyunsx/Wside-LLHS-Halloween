package states.menus;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;

class WSidesGalleryState extends MusicBeatState
{
	static final ART = ['blue-sticker', 'christmas', 'spookpostor', 'christmas-hard', 'guest-appearance'];
	static final TITLES = ['Blue', 'Christmas', 'Spookpostor', 'Christmas Hard', 'Guest Appearance'];

	var pictures:Array<FlxSprite> = [];
	var caption:FlxText;
	var selected:Int = 0;
	var leaving:Bool = false;

	override function create()
	{
		WSidesMenu.addGalleryBackdrop(this);

		var heading = WSidesMenu.label(0, 30, FlxG.width, 'Gallery', 43);
		heading.alignment = CENTER;
		add(heading);

		for (i in 0...ART.length)
		{
			var picture = WSidesMenu.art(ART[i], 0, 0, i == 0 ? 420 : 790);
			picture.screenCenter(XY);
			pictures.push(picture);
			add(picture);
		}

		caption = WSidesMenu.label(0, 603, FlxG.width, '', 28);
		caption.alignment = CENTER;
		add(caption);
		#if mobile
		var hint = WSidesMenu.label(0, 669, FlxG.width, 'Swipe to browse', 20);
		hint.alignment = CENTER;
		add(hint);
		addTouchMenu();
		#else
		var controlsHint = WSidesMenu.label(0, 661, FlxG.width, '←   →     Browse artwork      Esc   Back', 20);
		controlsHint.alignment = CENTER;
		add(controlsHint);
		#end
		select();
		super.create();
	}

	override function update(elapsed:Float)
	{
		if (!leaving && controls.BACK)
		{
			leaving = true;
			WSidesMenu.click(0.5, 0.8);
			MusicBeatState.switchState(new MainMenuState());
		}
		else if (!leaving && (controls.UI_LEFT_P || controls.UI_RIGHT_P #if mobile || touchMenu.swipeX != 0 #end))
		{
			selected = (selected + ART.length + (controls.UI_LEFT_P #if mobile || touchMenu.swipeX > 0 #end ? -1 : 1)) % ART.length;
			select();
			WSidesMenu.click(0.36, 1.25);
		}
		super.update(elapsed);
	}

	function select():Void
	{
		for (i in 0...pictures.length)
			pictures[i].visible = i == selected;
		caption.text = TITLES[selected] + '   (' + (selected + 1) + '/' + ART.length + ')';
	}
}
