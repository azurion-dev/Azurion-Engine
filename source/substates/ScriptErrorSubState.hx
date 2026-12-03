package substates;

import lime.system.Clipboard;

class ScriptErrorSubState extends MusicBeatSubstate
{
	var message:String;
	var copyButton:FlxSprite;
	var copyText:FlxText;
	var copiedTimer:Float = 0;

	public function new(message:String)
	{
		this.message = message;
		super();
	}

	override function create()
	{
		var bg:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.alpha = 0.92;
		add(bg);

		var title:FlxText = new FlxText(40, 25, FlxG.width - 80, 'SCRIPT ERROR', 32);
		title.setFormat(Paths.font('vcr.ttf'), 32, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(title);

		var body:FlxText = new FlxText(40, 95, FlxG.width - 80, message, 20);
		body.setFormat(Paths.font('vcr.ttf'), 20, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(body);

		copyButton = new FlxSprite(40, FlxG.height - 70).makeGraphic(240, 42, FlxColor.BLACK);
		copyButton.alpha = 0.8;
		add(copyButton);
		copyText = new FlxText(copyButton.x, copyButton.y + 8, copyButton.width, 'COPY ERROR', 20);
		copyText.setFormat(Paths.font('vcr.ttf'), 20, FlxColor.WHITE, CENTER);
		add(copyText);

		var hint:FlxText = new FlxText(310, FlxG.height - 62, FlxG.width - 350, 'ENTER: return to song pause', 18);
		hint.setFormat(Paths.font('vcr.ttf'), 18, FlxColor.WHITE, LEFT);
		add(hint);
		super.create();
	}

	override function update(elapsed:Float)
	{
		copiedTimer -= elapsed;
		if(copiedTimer <= 0) copyText.text = 'COPY ERROR';
		if(FlxG.mouse.justPressed && FlxG.mouse.overlaps(copyButton))
		{
			Clipboard.text = message;
			copyText.text = 'COPIED';
			copiedTimer = 1.5;
		}

		if(controls.ACCEPT || controls.BACK)
		{
			var game:PlayState = PlayState.instance;
			close();
			if(game != null)
				game.openPauseMenu();
			return;
		}
		super.update(elapsed);
	}
}
