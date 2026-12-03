package options;

import states.MainMenuState;
import backend.StageData;
#if MODS_ALLOWED
import backend.Mods;
import sys.FileSystem;
import sys.io.File;
#end

class OptionsState extends MusicBeatState
{
	// ---- layout (same language as the freeplay) ----
	static inline final TAB_X:Int = 48;
	static inline final TAB_Y:Int = 112;
	static inline final TAB_W:Int = 360;
	static inline final TAB_H:Int = 516;
	static inline final ROW_H:Int = 64;
	static inline final INFO_X:Int = 440;
	static inline final INFO_W:Int = 800;

	var options:Array<String> = [
		'Note Colors',
		'Controls',
		'Adjust Delay and Combo',
		'Graphics',
		'Visuals',
		'Gameplay'
		#if TRANSLATIONS_ALLOWED , 'Language' #end
	];

	var tabTexts:Array<FlxText> = [];
	var tabHighlight:FlxSprite;
	var accentBar:FlxSprite;
	var infoAccent:FlxSprite;
	var bigTitle:FlxText;
	var infoCount:FlxText;
	var infoHint:FlxText;

	#if MODS_ALLOWED
	private var modSettings:Array<Dynamic> = null;
	#end
	private static var curSelected:Int = 0;
	public static var menuBG:FlxSprite;
	public static var onPlayState:Bool = false;

	function openSelectedSubstate(label:String) {
		switch(label)
		{
			case 'Note Colors':
				openSubState(new options.NotesColorSubState());
			case 'Controls':
				openSubState(new options.ControlsSubState());
			case 'Graphics':
				openSubState(new options.GraphicsSettingsSubState());
			case 'Visuals':
				openSubState(new options.VisualsSettingsSubState());
			case 'Gameplay':
				openSubState(new options.GameplaySettingsSubState());
			case 'Adjust Delay and Combo':
				MusicBeatState.switchState(new options.NoteOffsetState());
			case 'Language':
				openSubState(new options.LanguageSubState());
			case 'Mod Settings':
				#if MODS_ALLOWED
				var pack:Dynamic = Mods.getPack(Mods.currentModDirectory);
				var modName:String = (pack != null && pack.name != null) ? pack.name : Mods.currentModDirectory;
				openSubState(new options.ModSettingsSubState(modSettings, Mods.currentModDirectory, modName));
				#end
		}
	}

	#if MODS_ALLOWED
	function loadCurrentModSettings():Array<Dynamic>
	{
		if(Mods.currentModDirectory == null || Mods.currentModDirectory.length < 1)
			return null;

		var path:String = Paths.mods('${Mods.currentModDirectory}/data/settings.json');
		if(!FileSystem.exists(path)) return null;

		try
		{
			return cast tjson.TJSON.parse(File.getContent(path));
		}
		catch(e:Dynamic)
		{
			trace('Could not load mod settings for Options: $e');
		}
		return null;
	}
	#end

	override function create()
	{
		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end

		// ---------------- background ----------------
		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		bg.antialiasing = ClientPrefs.data.antialiasing;
		bg.color = 0xFF473B5C;
		bg.screenCenter();
		add(bg);

		var shade:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF0B0812);
		shade.alpha = 0.4;
		add(shade);

		// ---------------- header ----------------
		var title:FlxText = new FlxText(46, 28, 500, 'OPTIONS', 40);
		title.setFormat(Paths.font('vcr.ttf'), 40, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		title.borderSize = 2;
		add(title);

		#if MODS_ALLOWED
		modSettings = loadCurrentModSettings();
		if(modSettings != null && modSettings.length > 0)
			options.push('Mod Settings');
		#end

		// ---------------- side tabs ----------------
		var tabPanel:FlxSprite = new FlxSprite(TAB_X - 8, TAB_Y - 12).makeGraphic(TAB_W + 16, TAB_H + 24, 0xFF17121F);
		tabPanel.alpha = 0.8;
		add(tabPanel);
		accentBar = new FlxSprite(TAB_X - 8, TAB_Y - 12).makeGraphic(6, TAB_H + 24, FlxColor.WHITE);
		add(accentBar);

		tabHighlight = new FlxSprite(TAB_X + 8, TAB_Y).makeGraphic(TAB_W - 16, ROW_H - 8, FlxColor.WHITE);
		tabHighlight.alpha = 0.13;
		add(tabHighlight);

		for (num => option in options)
		{
			var label:String = Language.getPhrase('options_$option', option).toUpperCase();
			var tab:FlxText = new FlxText(TAB_X + 24, TAB_Y + 14 + num * ROW_H, TAB_W - 40, label, 26);
			tab.setFormat(Paths.font('vcr.ttf'), 26, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			tab.borderSize = 2;
			add(tab);
			tabTexts.push(tab);
		}

		// ---------------- info panel (right side) ----------------
		var infoPanel:FlxSprite = new FlxSprite(INFO_X - 20, TAB_Y - 12).makeGraphic(INFO_W + 40, TAB_H + 24, 0xFF17121F);
		infoPanel.alpha = 0.8;
		add(infoPanel);
		infoAccent = new FlxSprite(INFO_X - 20, TAB_Y - 12).makeGraphic(INFO_W + 40, 6, FlxColor.WHITE);
		add(infoAccent);

		var infoLabel:FlxText = new FlxText(INFO_X, 120, INFO_W, 'SELECTED SECTION', 16);
		infoLabel.setFormat(Paths.font('vcr.ttf'), 16, 0xFFD6C9E8, LEFT);
		add(infoLabel);

		bigTitle = new FlxText(INFO_X, 170, INFO_W, '', 48);
		bigTitle.setFormat(Paths.font('vcr.ttf'), 48, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		bigTitle.borderSize = 2;
		add(bigTitle);

		infoCount = new FlxText(INFO_X, 250, INFO_W, '', 18);
		infoCount.setFormat(Paths.font('vcr.ttf'), 18, 0xFFD6C9E8, LEFT);
		add(infoCount);

		var divider:FlxSprite = new FlxSprite(INFO_X, 340).makeGraphic(INFO_W, 2, FlxColor.WHITE);
		divider.alpha = 0.15;
		add(divider);

		infoHint = new FlxText(INFO_X, 370, INFO_W, 'Press ENTER to open', 22);
		infoHint.setFormat(Paths.font('vcr.ttf'), 22, 0xFFE7DDF0, LEFT);
		add(infoHint);

		// ---------------- footer ----------------
		var bottomBG:FlxSprite = new FlxSprite(0, FlxG.height - 42).makeGraphic(FlxG.width, 42, 0xFF17121F);
		bottomBG.alpha = 0.88;
		add(bottomBG);

		var bottomText:FlxText = new FlxText(bottomBG.x + 20, bottomBG.y + 12, FlxG.width - 40, 'UP / DOWN to choose / ENTER to open / BACK to return', 16);
		bottomText.setFormat(Paths.font('vcr.ttf'), 16, 0xFFE7DDF0, CENTER);
		bottomText.scrollFactor.set();
		add(bottomText);

		changeSelection();
		ClientPrefs.saveSettings();

		super.create();
	}

	override function closeSubState()
	{
		super.closeSubState();
		ClientPrefs.saveSettings();
		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (controls.UI_UP_P)
			changeSelection(-1);
		if (controls.UI_DOWN_P)
			changeSelection(1);

		if (controls.BACK)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'));
			if(onPlayState)
			{
				StageData.loadDirectory(PlayState.SONG);
				LoadingState.loadAndSwitchState(new PlayState());
				FlxG.sound.music.volume = 0;
			}
			else MusicBeatState.switchState(new MainMenuState());
		}
		else if (controls.ACCEPT) openSelectedSubstate(options[curSelected]);
	}

	function changeSelection(change:Int = 0)
	{
		curSelected = FlxMath.wrap(curSelected + change, 0, options.length - 1);

		for (num => tab in tabTexts)
			tab.alpha = (num == curSelected) ? 1 : 0.55;

		tabHighlight.y = tabTexts[curSelected].y - 6;

		var name:String = Language.getPhrase('options_' + options[curSelected], options[curSelected]);
		bigTitle.text = name.toUpperCase();
		infoCount.text = (curSelected + 1) + ' / ' + options.length;

		FlxG.sound.play(Paths.sound('scrollMenu'));
	}

	override function destroy()
	{
		ClientPrefs.loadPrefs();
		super.destroy();
	}
}
