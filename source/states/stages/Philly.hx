package states.stages;

import states.stages.objects.*;
import objects.Character;

class Philly extends BaseStage
{
	var phillyLightsColors:Array<FlxColor>;
	// FlxSprite (not BGSprite): sprites that come from the stage file (json / xml / azstages) are NOT BGSprites,
	// casting them to BGSprite gives null, which was the cause of the "Null Object Reference" crashes.
	var phillyWindow:FlxSprite;
	var phillyStreet:FlxSprite;
	var phillyTrain:PhillyTrain;
	var curLight:Int = -1;

	override function create()
	{
		var stageFile:Bool = hasStageObjects();
		phillyLightsColors = [0xFF31A2FD, 0xFF31FD8C, 0xFFFB33F5, 0xFFFD4531, 0xFFFBA633];

		// Without a stage file (or with one that has no sprites) the stage is built here, like vanilla.
		if(!stageFile)
		{
			if(!ClientPrefs.data.lowQuality)
				add(new BGSprite('stages/philly/sky', -100, 0, 0.1, 0.1));

			var city:BGSprite = new BGSprite('stages/philly/city', -10, 0, 0.3, 0.3);
			city.setGraphicSize(Std.int(city.width * 0.85));
			city.updateHitbox();
			add(city);

			var window:BGSprite = new BGSprite('stages/philly/window', -10, 0, 0.3, 0.3);
			window.setGraphicSize(Std.int(window.width * 0.85));
			window.updateHitbox();
			window.alpha = 0;
			add(window);
			phillyWindow = window;

			if(!ClientPrefs.data.lowQuality)
				add(new BGSprite('stages/philly/behindTrain', -40, 50));
		}

		phillyTrain = new PhillyTrain(2000, 360);
		add(phillyTrain);

		if(!stageFile)
		{
			var street:BGSprite = new BGSprite('stages/philly/street', -40, 50);
			add(street);
			phillyStreet = street;
		}
	}

	// Runs after the PlayState added the sprites of the stage file, so they can be found now.
	override function createPost()
	{
		if(hasStageObjects())
		{
			phillyWindow = findObject('phillyWindow', 'philly/window');
			phillyStreet = findObject('phillyStreet', 'philly/street');

			// In a stage file the train was added before every sprite (so it was hidden behind them).
			// Vanilla order is: ... window, behindTrain, train, street, characters.
			if(phillyTrain != null)
			{
				remove(phillyTrain, true);
				var idx:Int = (phillyStreet != null) ? members.indexOf(phillyStreet) : -1;
				if(idx >= 0) insert(idx, phillyTrain);
				else addBehindGF(phillyTrain);
			}
		}

		if(phillyWindow == null)
		{
			trace('[Philly] no phillyWindow in the stage, creating one');
			var window:BGSprite = new BGSprite('stages/philly/window', -10, 0, 0.3, 0.3);
			window.setGraphicSize(Std.int(window.width * 0.85));
			window.updateHitbox();
			if(phillyStreet != null && members.indexOf(phillyStreet) >= 0) insert(members.indexOf(phillyStreet), window);
			else addBehindGF(window);
			phillyWindow = window;
		}

		// the window is only visible when it lights up (the editor copy is saved at 100% opacity)
		phillyWindow.alpha = 0;
	}

	override function update(elapsed:Float)
	{
		if(phillyWindow != null)
			phillyWindow.alpha -= (Conductor.crochet / 1000) * elapsed * 1.5;
	}

	override function beatHit()
	{
		if(phillyTrain != null) phillyTrain.beatHit(curBeat);

		if(curBeat % 4 == 0 && phillyWindow != null)
		{
			curLight = FlxG.random.int(0, phillyLightsColors.length - 1, [curLight]);
			phillyWindow.color = phillyLightsColors[curLight];
			phillyWindow.alpha = 1;
		}
	}

	/** Finds a sprite from the stage file by its name, or by the image it uses if the name was changed. */
	function findObject(name:String, imageKey:String):FlxSprite
	{
		var obj:Dynamic = getStageObject(name);
		if(obj != null && Std.isOfType(obj, FlxSprite)) return cast obj;

		for (m in members)
		{
			if(m == null || !Std.isOfType(m, FlxSprite)) continue;
			var spr:FlxSprite = cast m;
			if(spr.graphic != null && spr.graphic.key != null && spr.graphic.key.indexOf(imageKey) >= 0)
				return spr;
		}
		return null;
	}
}
