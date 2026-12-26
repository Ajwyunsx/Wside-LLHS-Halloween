// Modified by Ajwwk for Wside LLH's Halloween.
package states.menus;

#if desktop
import util.Discord.DiscordClient;
#end
import data.Highscore;
import data.Paths;
import data.WeekData;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.system.FlxSound;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import song.Song;
import states.editors.ChartingState;
import states.game.PlayState;
import states.substates.ResetScoreSubState;
import util.CoolUtil;

using StringTools;

private typedef BookEntry =
{
	var name:String;
	var icon:String;
	var week:Int;
	var page:FlxSprite;
}

class FreeplayState extends MusicBeatState
{
	static final PAGES = ['christmas', 'spookpostor', 'christmas-hard', 'guest-appearance'];
	static var curSelected:Int = 0;
	static var lastDifficulty:String = '';
	public static var vocals:FlxSound;

	var songs:Array<BookEntry> = [];
	var pageNumber:FlxText;
	var scoreText:FlxText;
	var difficultyText:FlxText;
	var difficulty:Int = 0;
	var previewing:Bool = false;
	var leaving:Bool = false;

	override function create()
	{
		#if desktop
		DiscordClient.changePresence("In the Menus", null);
		#end
		PlayState.isStoryMode = false;
		WeekData.reloadWeekFiles(false);

		add(WSidesMenu.art('freeplay-room', 0, 0, FlxG.width));
		for (i in 0...WeekData.weeksList.length)
		{
			var week = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
			if (!week.startUnlocked && week.weekBefore != null && week.weekBefore.length > 0
				&& StoryMenuState.weekCompleted.get(week.weekBefore) != true)
				continue;

			for (song in week.songs)
			{
				var key = Paths.formatToSongPath(song[0]);
				if (!PAGES.contains(key))
					continue;

				var page = WSidesMenu.art(key, 54, 187, 840);
				page.visible = false;
				add(page);
				songs.push({name: song[0], icon: song[1], week: i, page: page});
			}
		}

		pageNumber = WSidesMenu.label(0, 30, FlxG.width, 'No songs available', 30);
		pageNumber.alignment = CENTER;
		add(pageNumber);

		difficultyText = WSidesMenu.label(900, 76, 350, '', 18);
		difficultyText.alignment = RIGHT;
		add(difficultyText);

		add(WSidesMenu.art('freeplay-footer', 0, FlxG.height - 72, FlxG.width));
		scoreText = WSidesMenu.label(213, FlxG.height - 52, 320, '—', 28);
		add(scoreText);
		add(WSidesMenu.label(1143, FlxG.height - 61, 136, 'MOVE\nSELECTION', 16));
		#if mobile
		addTouchMenu(null, false);
		FlxG.mouse.visible = false;
		#else
		FlxG.mouse.visible = true;
		#end

		if (songs.length > 0)
			select(curSelected);
		super.create();
	}

	override function update(elapsed:Float)
	{
		if (!leaving && subState == null)
		{
			#if mobile
			if (touchMenu.tap)
			{
				if (touchMenu.y >= FlxG.height - 72)
					clickFooter(touchMenu.x, touchMenu.y);
				else if (songs.length > 0 && touchMenu.startedOn(difficultyText, 8) && CoolUtil.difficulties.length > 1)
					changeDifficulty(1);
				else if (songs.length > 0 && touchMenu.startedOn(songs[curSelected].page))
					startSong();
			}
			else if (songs.length > 0 && touchMenu.swipeX != 0)
				turnPage(touchMenu.swipeX > 0 ? -1 : 1);
			else if (songs.length > 0 && touchMenu.longPress)
			{
				if (touchMenu.y >= FlxG.height - 72 && touchMenu.x < 552)
					resetScore();
				#if PRELOAD_ALL
				else if (touchMenu.startedOn(songs[curSelected].page))
					togglePreview();
				#end
			}
			else
			#end
			if (controls.BACK)
				back();
			else if (songs.length > 0)
			{
				var previous = controls.UI_LEFT_P || controls.UI_UP_P;
				var next = controls.UI_RIGHT_P || controls.UI_DOWN_P;
				if (previous || next)
					turnPage(previous ? -1 : 1);
				else if (FlxG.mouse.wheel != 0)
					turnPage(-FlxG.mouse.wheel);
				#if PRELOAD_ALL
				else if (FlxG.keys.justPressed.SPACE)
					togglePreview();
				#end
				else if (controls.ACCEPT)
					startSong();
				else if (controls.RESET)
					resetScore();
				else if (FlxG.keys.justPressed.Q || FlxG.keys.justPressed.E)
					changeDifficulty(FlxG.keys.justPressed.Q ? -1 : 1);
			}

			#if !mobile
			if (!leaving && FlxG.mouse.justPressed)
				clickFooter(FlxG.mouse.x, FlxG.mouse.y);
			#end
		}
		super.update(elapsed);
	}

	function resetScore():Void
	{
		WSidesMenu.click(0.35);
		var entry = songs[curSelected];
		openSubState(new ResetScoreSubState(entry.name, difficulty, entry.icon));
	}

	function clickFooter(x:Float, y:Float):Void
	{
		if (y < FlxG.height - 72)
			return;

		if (x >= 795 && x < 969)
			back();
		else if (songs.length > 0)
		{
			if (x >= 552 && x < 795)
				startSong();
			else if (x >= 969 && x < 1055)
				turnPage(-1);
			else if (x >= 1055)
				turnPage(1);
		}
	}

	function select(index:Int):Void
	{
		curSelected = ((index % songs.length) + songs.length) % songs.length;
		var entry = songs[curSelected];
		for (song in songs)
			song.page.visible = song == entry;

		PlayState.storyWeek = entry.week;
		var weekDifficulties = WeekData.getCurrentWeek().difficulties;
		CoolUtil.difficulties = weekDifficulties == null ? [] : weekDifficulties.split(',').map(StringTools.trim).filter(function(name) return name != '');
		if (CoolUtil.difficulties.length == 0)
			CoolUtil.difficulties = CoolUtil.defaultDifficulties.copy();

		difficulty = CoolUtil.difficulties.indexOf(lastDifficulty);
		if (difficulty < 0)
			difficulty = Std.int(Math.max(0, CoolUtil.difficulties.indexOf(CoolUtil.defaultDifficulty)));

		pageNumber.text = '(' + (curSelected + 1) + '/' + songs.length + ')';
		refreshScore();
	}

	function turnPage(delta:Int):Void
	{
		if (songs.length < 2)
			return;
		stopPreview();
		select(curSelected + delta);
		WSidesMenu.click(0.36, 1.25);
	}

	function changeDifficulty(delta:Int):Void
	{
		var count = CoolUtil.difficulties.length;
		if (count < 2)
			return;
		stopPreview();
		difficulty = (difficulty + count + delta) % count;
		lastDifficulty = CoolUtil.difficulties[difficulty];
		refreshScore();
		WSidesMenu.click(0.36, 1.25);
	}

	function refreshScore():Void
	{
		if (songs.length == 0)
			return;

		PlayState.storyDifficulty = difficulty;
		var name = songs[curSelected].name;
		var hundredths = Std.int(Math.floor(Highscore.getRating(name, difficulty) * 10000));
		var accuracy = Std.int(hundredths / 100) + '.' + StringTools.lpad(Std.string(hundredths % 100), '0', 2);
		scoreText.text = Highscore.getScore(name, difficulty) + ' (' + accuracy + '%)';
		difficultyText.text = CoolUtil.difficulties.length > 1 ? 'Q / E   ' + CoolUtil.difficultyString() : '';
	}

	override function closeSubState()
	{
		super.closeSubState();
		refreshScore();
	}

	function startSong():Void
	{
		leaving = true;
		WSidesMenu.click(0.75);
		var folder = Paths.formatToSongPath(songs[curSelected].name);
		PlayState.SONG = Song.loadFromJson(Highscore.formatSong(folder, difficulty), folder);
		PlayState.isStoryMode = false;
		destroyFreeplayVocals();
		if (FlxG.keys.pressed.SHIFT)
			LoadingState.loadAndSwitchState(new ChartingState(), true);
		else
			LoadingState.loadAndSwitchState(new PlayState(), true);
	}

	function togglePreview():Void
	{
		if (previewing)
		{
			stopPreview();
			return;
		}

		#if PRELOAD_ALL
		var folder = Paths.formatToSongPath(songs[curSelected].name);
		var chart = Song.loadFromJson(Highscore.formatSong(folder, difficulty), folder);
		FlxG.sound.playMusic(Paths.inst(folder), 0.7);
		if (chart.needsVoices)
		{
			vocals = new FlxSound().loadEmbedded(Paths.voices(folder), true);
			FlxG.sound.list.add(vocals);
			vocals.volume = 0.7;
			vocals.play();
		}
		previewing = true;
		#end
	}

	function stopPreview():Void
	{
		if (!previewing)
			return;
		destroyFreeplayVocals();
		WSidesMenu.playMusic();
		previewing = false;
	}

	function back():Void
	{
		leaving = true;
		stopPreview();
		WSidesMenu.click(0.5, 0.8);
		MusicBeatState.switchState(new MainMenuState());
	}

	public static function destroyFreeplayVocals():Void
	{
		if (vocals != null)
		{
			FlxG.sound.list.remove(vocals, true);
			vocals.destroy();
			vocals = null;
		}
	}

	override function destroy()
	{
		destroyFreeplayVocals();
		FlxG.mouse.visible = false;
		super.destroy();
	}
}
