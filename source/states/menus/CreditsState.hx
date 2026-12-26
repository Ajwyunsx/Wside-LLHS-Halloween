// Modified by Ajwwk for Wside LLH's Halloween.
package states.menus;

#if desktop
import util.Discord.DiscordClient;
#end
import data.Paths;
import flixel.FlxG;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import objects.AttachedSprite;
import util.CoolUtil;

class CreditsState extends MusicBeatState
{
	var curSelected:Int = -1;

	private var grpOptions:FlxTypedGroup<FlxText>;
	private var creditsStuff:Array<Array<String>> = [
		// Name - Icon name - Description - Link - BG Color
		['Wside 制作组'],
		['龙龙虎', null, '主创 画师', 'https://b23.tv/Gzc0jY5'],
		['零挽', null, '副创 谱师(与事件) 编程', 'https://b23.tv/Z3KBI35'],
		['BRIGHT', null, '画师', 'https://b23.tv/rItoPEp'],
		['正月', null, '曲师', 'https://b23.tv/1vI48qU'],
		['你敢票我吗', null, '曲师', 'https://b23.tv/bUcwAJQ'],
		['Proto小橙子', null, '曲师 K帧', 'https://b23.tv/3x82u8M'],
		['舞线块', null, '谱师', 'https://b23.tv/0e1Pd0o'],
		['quiteagreen', null, '谱师', 'https://b23.tv/05XW8vV'],
		['Ajwwk', null, '编程', 'https://b23.tv/UdUjB6Y'],
		[''],
		['Psych Engine Team'],
		[
			'Shadow Mario',
			'shadowmario',
			'Main Programmer of Psych Engine',
			'https://twitter.com/Shadow_Mario_',
			'444444'
		],
		[
			'RiverOaken',
			'river',
			'Main Artist/Animator of Psych Engine',
			'https://twitter.com/RiverOaken',
			'B42F71'
		],
		[
			'shubs',
			'shubs',
			'Additional Programmer of Psych Engine',
			'https://twitter.com/yoshubs',
			'5E99DF'
		],
		[''],
		['Former Engine Members'],
		[
			'bb-panzu',
			'bb',
			'Ex-Programmer of Psych Engine',
			'https://twitter.com/bbsub3',
			'3E813A'
		],
		[''],
		['Engine Contributors'],
		[
			'iFlicky',
			'flicky',
			'Composer of Psync and Tea Time\nMade the Dialogue Sounds',
			'https://twitter.com/flicky_i',
			'9E29CF'
		],
		[
			'SqirraRNG',
			'sqirra',
			'Crash Handler and Base code for\nChart Editor\'s Waveform',
			'https://twitter.com/gedehari',
			'E1843A'
		],
		[
			'EliteMasterEric',
			'mastereric',
			'Runtime Shaders support',
			'https://twitter.com/EliteMasterEric',
			'FFBD40'
		],
		[
			'PolybiusProxy',
			'proxy',
			'Original video playback integration',
			'https://twitter.com/polybiusproxy',
			'DCD294'
		],
		[
			'KadeDev',
			'kade',
			'Fixed some cool stuff on Chart Editor\nand other PRs',
			'https://twitter.com/kade0912',
			'64A250'
		],
		[
			'Keoiki',
			'keoiki',
			'Note Splash Animations',
			'https://twitter.com/Keoiki_',
			'D2D2D2'
		],
		[
			'Nebula the Zorua',
			'nebula',
			'LUA JIT Fork and some Lua reworks',
			'https://twitter.com/Nebula_Zorua',
			'7D40B2'
		],
		[
			'Smokey',
			'smokey',
			'Sprite Atlas Support',
			'https://twitter.com/Smokey_5_',
			'483D92'
		],
		[''],
		["Funkin' Crew"],
		[
			'ninjamuffin99',
			'ninjamuffin99',
			"Programmer of Friday Night Funkin'",
			'https://twitter.com/ninja_muffin99',
			'CF2D2D'
		],
		[
			'PhantomArcade',
			'phantomarcade',
			"Animator of Friday Night Funkin'",
			'https://twitter.com/PhantomArcade3K',
			'FADC45'
		],
		[
			'evilsk8r',
			'evilsk8r',
			"Artist of Friday Night Funkin'",
			'https://twitter.com/evilsk8r',
			'5ABD4B'
		],
		[
			'kawaisprite',
			'kawaisprite',
			"Composer of Friday Night Funkin'",
			'https://twitter.com/kawaisprite',
			'378FC7'
		]
	];

	var descText:FlxText;
	var descBox:AttachedSprite;

	var offsetThing:Float = #if mobile -135 #else -75 #end;

	override function create()
	{
		#if desktop
		// Updating Discord Rich Presence
		DiscordClient.changePresence("In the Menus", null);
		#end

		persistentUpdate = true;
		WSidesMenu.addGalleryBackdrop(this);

		var creditFont = Paths.font('zhcn.otf');
		grpOptions = new FlxTypedGroup<FlxText>();
		add(grpOptions);

		for (i in 0...creditsStuff.length)
		{
			var isSelectable = !unselectableCheck(i);
			var credit = creditsStuff[i];
			var label = new FlxText(0, 0, 0, credit[0]);
			label.setFormat(creditFont, isSelectable ? 48 : 40, FlxColor.WHITE, LEFT, OUTLINE, FlxColor.BLACK);
			label.scrollFactor.set();
			grpOptions.add(label);

			if (isSelectable)
			{
				if (credit[1] != null)
				{
					var icon = new AttachedSprite('credits/' + credit[1]);
					icon.xAdd = label.width + 10;
					icon.yAdd = (label.height - icon.height) / 2;
					icon.sprTracker = label;
					icon.copyVisible = true;
					add(icon);
				}
				if (curSelected == -1)
					curSelected = i;
			}
		}

		descBox = new AttachedSprite();
		descBox.makeGraphic(1, 1, FlxColor.BLACK);
		descBox.xAdd = -10;
		descBox.yAdd = -10;
		descBox.alphaMult = 0.6;
		descBox.alpha = 0.6;
		add(descBox);

		descText = new FlxText(50, FlxG.height + offsetThing - 25, FlxG.width - 100, '', 32);
		descText.setFormat(creditFont, 32, FlxColor.WHITE, CENTER);
		descText.scrollFactor.set();
		descBox.sprTracker = descText;
		add(descText);
		#if mobile
		addTouchMenu();
		#end

		changeSelection();
		positionCredits(1);
		super.create();
	}

	var quitting:Bool = false;
	var holdTime:Float = 0;

	override function update(elapsed:Float)
	{
		if (FlxG.sound.music.volume < 0.7)
		{
			FlxG.sound.music.volume += 0.5 * FlxG.elapsed;
		}

		if (!quitting)
		{
			if (creditsStuff.length > 1)
			{
				var shiftMult:Int = 1;
				if (FlxG.keys.pressed.SHIFT)
					shiftMult = 3;

				var upP = controls.UI_UP_P #if mobile || touchMenu.swipeY > 0 #end;
				var downP = controls.UI_DOWN_P #if mobile || touchMenu.swipeY < 0 #end;

				if (upP)
				{
					changeSelection(-shiftMult);
					holdTime = 0;
				}
				if (downP)
				{
					changeSelection(shiftMult);
					holdTime = 0;
				}

				if (controls.UI_DOWN || controls.UI_UP)
				{
					var checkLastHold:Int = Math.floor((holdTime - 0.5) * 10);
					holdTime += elapsed;
					var checkNewHold:Int = Math.floor((holdTime - 0.5) * 10);

					if (holdTime > 0.5 && checkNewHold - checkLastHold > 0)
					{
						changeSelection((checkNewHold - checkLastHold) * (controls.UI_UP ? -shiftMult : shiftMult));
					}
				}
			}

			var openLink = controls.ACCEPT;
			#if mobile
			if (touchMenu.tap)
			{
				for (i in 0...grpOptions.length)
				{
					var label = grpOptions.members[i];
					if (!unselectableCheck(i) && label.visible && touchMenu.startedOn(label, 12))
					{
						if (i != curSelected)
							changeSelection(i - curSelected);
						openLink = true;
						break;
					}
				}
			}
			#end
			if (openLink && creditsStuff[curSelected][3] != null && creditsStuff[curSelected][3].length > 4)
			{
				CoolUtil.browserLoad(creditsStuff[curSelected][3]);
			}
			if (controls.BACK)
			{
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new MainMenuState());
				quitting = true;
			}
		}

		positionCredits(CoolUtil.boundTo(elapsed * 12, 0, 1));
		super.update(elapsed);
	}

	function positionCredits(amount:Float):Void
	{
		for (i in 0...grpOptions.length)
		{
			var label = grpOptions.members[i];
			var rowOffset = i - curSelected;
			var x = (FlxG.width - label.width) / 2;
			if (!unselectableCheck(i))
				x = rowOffset == 0 ? x - 70 : Math.max(32, 200 - 32 * Math.abs(rowOffset));
			var y = 300 + rowOffset * 82 - label.height / 2;
			label.setPosition(FlxMath.lerp(label.x, x, amount), FlxMath.lerp(label.y, y, amount));
			label.visible = label.y + label.height > 0 && label.y + label.height < FlxG.height + offsetThing - 35;
		}
	}

	var moveTween:FlxTween = null;

	function changeSelection(change:Int = 0)
	{
		FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
		do
		{
			curSelected += change;
			if (curSelected < 0)
				curSelected = creditsStuff.length - 1;
			if (curSelected >= creditsStuff.length)
				curSelected = 0;
		}
		while (unselectableCheck(curSelected));

		for (i in 0...grpOptions.length)
		{
			if (!unselectableCheck(i))
				grpOptions.members[i].alpha = i == curSelected ? 1 : 0.6;
		}

		descText.text = creditsStuff[curSelected][2];
		descText.y = FlxG.height - descText.height + offsetThing - 60;

		if (moveTween != null)
			moveTween.cancel();
		moveTween = FlxTween.tween(descText, {y: descText.y + 75}, 0.25, {ease: FlxEase.sineOut});

		descBox.setGraphicSize(Std.int(descText.width + 20), Std.int(descText.height + 25));
		descBox.updateHitbox();
	}

	private function unselectableCheck(num:Int):Bool
	{
		return creditsStuff[num].length <= 1;
	}
}
