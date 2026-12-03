package states.stages;

class Spooky extends BaseStage
{
	var halloweenBG:BGSprite;
	var stageCreatorHalloweenBG:FlxSprite;
	var stageCreatorIdleAnimation:String;
	override function create()
	{
		if(!ClientPrefs.data.lowQuality) {
			// High quality uses the normal frame and only plays the lightning
			// animation when a thunder strike happens.
			halloweenBG = new BGSprite('stages/spooky/halloween_bg', -200, -100, ['halloweem bg0', 'halloweem bg lightning strike']);
		} else {
			// Low quality uses the lightweight background without the thunder atlas.
			halloweenBG = new BGSprite('stages/spooky/halloween_bg_low', -200, -100);
		}
		add(halloweenBG);

		//PRECACHE SOUNDS
		Paths.returnSound('images/stages/spooky/thunder_1');
		Paths.returnSound('images/stages/spooky/thunder_2');

		//Monster cutscene
		if (isStoryMode && !seenCutscene)
		{
			switch(songName)
			{
				case 'monster':
					setStartCallback(monsterCutscene);
			}
		}
	}
	override function createPost()
	{
		// A stage-data object named halloween_bg replaces the built-in one.
		// halloween_bg_low is intentionally not used for the lightning animation.
		stageCreatorHalloweenBG = getStageObject('halloween_bg');
		if(stageCreatorHalloweenBG != null)
		{
			if(halloweenBG != null)
			{
				remove(halloweenBG, true);
				halloweenBG = null;
			}
			if(stageCreatorHalloweenBG.animation.curAnim != null)
				stageCreatorIdleAnimation = stageCreatorHalloweenBG.animation.curAnim.name;
		}
	}

	var lightningStrikeBeat:Int = 0;
	var lightningOffset:Int = 8;
	override function beatHit()
	{
		if (FlxG.random.bool(10) && curBeat > lightningStrikeBeat + lightningOffset)
		{
			lightningStrikeShit();
		}
	}

	function lightningStrikeShit():Void
	{
		FlxG.sound.play(Paths.returnSound('images/stages/spooky/thunder_' + FlxG.random.int(1, 2)));
		if(!ClientPrefs.data.lowQuality)
		{
			if(stageCreatorHalloweenBG != null && stageCreatorHalloweenBG.animation.getByName('lightning strike') != null)
			{
				stageCreatorHalloweenBG.animation.play('lightning strike', true);
				stageCreatorHalloweenBG.animation.finishCallback = function(name:String)
				{
					if(name == 'lightning strike' && stageCreatorIdleAnimation != null)
						stageCreatorHalloweenBG.animation.play(stageCreatorIdleAnimation, true);
				};
			}
			else if(halloweenBG != null)
				halloweenBG.animation.play('halloweem bg lightning strike', true);
		}

		lightningStrikeBeat = curBeat;
		lightningOffset = FlxG.random.int(8, 24);

		if(boyfriend.hasAnimation('scared'))
			boyfriend.playAnim('scared', true);

		if(dad.hasAnimation('scared'))
			dad.playAnim('scared', true);

		if(gf != null && gf.hasAnimation('scared'))
			gf.playAnim('scared', true);

		if(ClientPrefs.data.camZooms) {
			FlxG.camera.zoom += 0.015;
			camHUD.zoom += 0.03;

			if(!game.camZooming) { //Just a way for preventing it to be permanently zoomed until Skid & Pump hits a note
				FlxTween.tween(FlxG.camera, {zoom: defaultCamZoom}, 0.5);
				FlxTween.tween(camHUD, {zoom: 1}, 0.5);
			}
		}

	}

	function monsterCutscene()
	{
		inCutscene = true;
		camHUD.visible = false;

		FlxG.camera.focusOn(new FlxPoint(dad.getMidpoint().x + 150, dad.getMidpoint().y - 100));

		// character anims
		FlxG.sound.play(Paths.returnSound('images/stages/spooky/thunder_' + FlxG.random.int(1, 2)));
		if(gf != null) gf.playAnim('scared', true);
		boyfriend.playAnim('scared', true);

		// white flash
		var whiteScreen:FlxSprite = new FlxSprite().makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.WHITE);
		whiteScreen.scrollFactor.set();
		whiteScreen.blend = ADD;
		add(whiteScreen);
		FlxTween.tween(whiteScreen, {alpha: 0}, 1, {
			startDelay: 0.1,
			ease: FlxEase.linear,
			onComplete: function(twn:FlxTween)
			{
				remove(whiteScreen);
				whiteScreen.destroy();

				camHUD.visible = true;
				startCountdown();
			}
		});
	}
}
