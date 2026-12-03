package states;

import lime.system.Clipboard;

class ErrorState extends MusicBeatState
{
	public var acceptCallback:Void->Void;
	public var backCallback:Void->Void;
	public var errorMsg:String;
	public var fatal:Bool;
	public var logPath:String;

	public function new(error:String, accept:Void->Void = null, back:Void->Void = null, fatal:Bool = false, logPath:String = '')
	{
		this.errorMsg = error;
		this.acceptCallback = accept;
		this.backCallback = back;
		this.fatal = fatal;
		this.logPath = logPath;

		super();
	}

	public var errorSine:Float = 0;
	public var errorText:FlxText;
	var copyButton:FlxSprite;
	var copyText:FlxText;
	var copiedTimer:Float = 0;
	override function create()
	{
		var bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		FlxG.mouse.visible = true;
		bg.color = FlxColor.GRAY;
		bg.antialiasing = ClientPrefs.data.antialiasing;
		add(bg);
		bg.screenCenter();

		var title:FlxText = new FlxText(40, 25, FlxG.width - 80, fatal ? 'ENGINE CRASH' : 'SCRIPT ERROR', 32);
		title.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(title);

		errorText = new FlxText(40, 95, FlxG.width - 80, errorMsg, 20);
		errorText.setFormat(Paths.font("vcr.ttf"), 20, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		errorText.scrollFactor.set();
		errorText.borderSize = 1;
		add(errorText);

		copyButton = new FlxSprite(40, FlxG.height - 70).makeGraphic(240, 42, FlxColor.BLACK);
		copyButton.alpha = 0.8;
		add(copyButton);
		copyText = new FlxText(copyButton.x, copyButton.y + 8, copyButton.width, 'COPY ERROR', 20);
		copyText.setFormat(Paths.font("vcr.ttf"), 20, FlxColor.WHITE, CENTER);
		add(copyText);

		var hint:FlxText = new FlxText(310, FlxG.height - 62, FlxG.width - 350, fatal ? 'ENTER: return to menu' : 'ENTER: return to song pause', 18);
		hint.setFormat(Paths.font("vcr.ttf"), 18, FlxColor.WHITE, LEFT);
		add(hint);
		super.create();
	}

	override function destroy()
	{
		#if CRASH_HANDLER
		Main.resetCrashFlags();
		#end
		super.destroy();
	}

	override function update(elapsed:Float)
	{
		errorSine += 180 * elapsed;
		copiedTimer -= elapsed;
		if(copiedTimer <= 0) copyText.text = 'COPY ERROR';

		if(FlxG.mouse.justPressed && FlxG.mouse.overlaps(copyButton))
		{
			Clipboard.text = errorMsg;
			copyText.text = 'COPIED';
			copiedTimer = 1.5;
		}

		if(controls.ACCEPT && acceptCallback != null)
			acceptCallback();
		else if(controls.BACK && backCallback != null)
			backCallback();
		else if(controls.ACCEPT && fatal)
			MusicBeatState.switchState(new MainMenuState());

		super.update(elapsed);
	}

	public static function showScriptError(message:String):Void
	{
		if(PlayState.instance != null)
		{
			PlayState.instance.paused = true;
			PlayState.instance.openSubState(new substates.ScriptErrorSubState(message));
		}
		else
			MusicBeatState.switchState(new ErrorState(message));
	}
}
