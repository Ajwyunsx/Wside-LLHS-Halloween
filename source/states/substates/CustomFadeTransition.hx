// Modified by Ajwwk for Wside LLH's Halloween.
package states.substates;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxGradient;

class CustomFadeTransition extends MusicBeatSubstate
{
	public static var nextCamera:FlxCamera;

	final duration:Float;
	final isTransIn:Bool;
	var onFinished:Void->Void;
	var transitionCamera:FlxCamera;
	var fadeTween:FlxTween;

	public function new(duration:Float, isTransIn:Bool, ?onFinished:Void->Void)
	{
		super();
		this.duration = duration;
		this.isTransIn = isTransIn;
		this.onFinished = onFinished;
		transitionCamera = nextCamera;
		nextCamera = null;
	}

	override function create()
	{
		super.create();

		var camera = transitionCamera == null ? FlxG.camera : transitionCamera;
		var left = Math.floor(camera.viewMarginLeft) - 1;
		var verticalPadding = Math.ceil(camera.viewHeight / 128) + 1;
		var top = Math.floor(camera.viewMarginTop) - verticalPadding;
		var width = Math.ceil(camera.viewMarginRight) - left + 1;
		var height = Math.ceil(camera.viewMarginBottom) - top + verticalPadding;
		var colors = isTransIn
			? [FlxColor.TRANSPARENT, FlxColor.BLACK, FlxColor.BLACK]
			: [FlxColor.BLACK, FlxColor.BLACK, FlxColor.TRANSPARENT];

		// Keep the solid black area and the fade edge on one texture.
		var overlay = FlxGradient.createGradientFlxSprite(1, 512, colors);
		overlay.setGraphicSize(width, height * 2);
		overlay.updateHitbox();
		overlay.setPosition(left, top - (isTransIn ? height : height * 2));
		overlay.antialiasing = true;
		overlay.scrollFactor.set();
		overlay.cameras = [camera];
		add(overlay);

		fadeTween = FlxTween.tween(overlay, {y: isTransIn ? top + height : top}, duration, {
			onComplete: function(_)
			{
				fadeTween = null;
				var callback = onFinished;
				onFinished = null;
				if (isTransIn)
					close();
				else if (callback != null)
					callback();
			},
			ease: FlxEase.linear
		});
	}

	override function destroy()
	{
		if (fadeTween != null)
			fadeTween.cancel();
		fadeTween = null;
		onFinished = null;
		transitionCamera = null;
		super.destroy();
	}
}
