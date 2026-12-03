package states;

import backend.WeekData;
import backend.Highscore;
import backend.Song;

import objects.HealthIcon;
import objects.MusicPlayer;

import options.GameplayChangersSubstate;
import substates.ResetScoreSubState;

import flixel.FlxCamera;
import flixel.math.FlxMath;
import flixel.util.FlxDestroyUtil;

import openfl.utils.Assets;

import haxe.Json;

class FreeplayState extends MusicBeatState
{
	// ---- layout ----
	static inline final LIST_X:Int = 48;
	static inline final LIST_Y:Int = 112;
	static inline final LIST_W:Int = 696;
	static inline final LIST_H:Int = 516;
	static inline final ROW_H:Int = 76;
	static inline final INFO_X:Int = 800;
	static inline final INFO_W:Int = 420;

	var songs:Array<SongMetadata> = [];

	var selector:FlxText;
	private static var curSelected:Int = 0;
	var lerpSelected:Float = 0;
	var curDifficulty:Int = -1;
	private static var lastDifficultyName:String = Difficulty.getDefault();

	var scoreText:FlxText;
	var diffText:FlxText;
	var lerpScore:Int = 0;
	var lerpRating:Float = 0;
	var intendedScore:Int = 0;
	var intendedRating:Float = 0;

	private var grpSongs:FlxTypedGroup<FlxText>;
	private var curPlaying:Bool = false;

	private var iconArray:Array<HealthIcon> = [];

	var bg:FlxSprite;
	var intendedColor:Int;

	var missingTextBG:FlxSprite;
	var missingText:FlxText;

	var bottomString:String;
	var bottomText:FlxText;
	var bottomBG:FlxSprite;

	// ---- new ui ----
	var listCam:FlxCamera;
	var listHighlight:FlxSprite;
	var accentBar:FlxSprite;
	var infoAccent:FlxSprite;
	var scrollThumb:FlxSprite;
	var diffBG:FlxSprite;
	var bigIcon:HealthIcon;
	var selectedSongText:FlxText;
	var weekText:FlxText;
	var countText:FlxText;

	var player:MusicPlayer;

	override function create()
	{
		//Paths.clearStoredMemory();
		//Paths.clearUnusedMemory();
		
		persistentUpdate = true;
		PlayState.isStoryMode = false;
		WeekData.reloadWeekFiles(false);

		#if DISCORD_ALLOWED
		// Updating Discord Rich Presence
		DiscordClient.changePresence("In the Menus", null);
		#end

		if(WeekData.weeksList.length < 1)
		{
			FlxTransitionableState.skipNextTransIn = true;
			persistentUpdate = false;
			MusicBeatState.switchState(new states.ErrorState("NO WEEKS ADDED FOR FREEPLAY\n\nPress ACCEPT to go to the Week Editor Menu.\nPress BACK to return to Main Menu.",
				function() MusicBeatState.switchState(new states.editors.WeekEditorState()),
				function() MusicBeatState.switchState(new states.MainMenuState())));
			return;
		}

		var rnd:SongMetadata = new SongMetadata('Random', 0, 'face', FlxColor.fromRGB(141, 141, 141));
		rnd.isRandom = true;
		songs.push(rnd);

		for (i in 0...WeekData.weeksList.length)
		{
			if(weekIsLocked(WeekData.weeksList[i])) continue;

			var leWeek:WeekData = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
			var leSongs:Array<String> = [];
			var leChars:Array<String> = [];

			for (j in 0...leWeek.songs.length)
			{
				leSongs.push(leWeek.songs[j][0]);
				leChars.push(leWeek.songs[j][1]);
			}

			WeekData.setDirectoryFromWeek(leWeek);
			for (song in leWeek.songs)
			{
				var colors:Array<Int> = song[2];
				if(colors == null || colors.length < 3)
				{
					colors = [146, 113, 253];
				}
				addSong(song[0], i, song[1], FlxColor.fromRGB(colors[0], colors[1], colors[2]));
			}
		}
		Mods.loadTopMod();

		// ---------------- background ----------------
		bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		bg.antialiasing = ClientPrefs.data.antialiasing;
		add(bg);
		bg.screenCenter();
		bg.color = 0xFF473B5C;

		var shade:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF0B0812);
		shade.alpha = 0.4;
		add(shade);

		// ---------------- header ----------------
		var freeplayTitle:FlxText = new FlxText(46, 28, 500, 'FREEPLAY', 40);
		freeplayTitle.setFormat(Paths.font('vcr.ttf'), 40, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		freeplayTitle.borderSize = 2;
		add(freeplayTitle);

		countText = new FlxText(540, 44, 212, '', 20);
		countText.setFormat(Paths.font('vcr.ttf'), 20, 0xFFD6C9E8, RIGHT);
		add(countText);

		// ---------------- panels ----------------
		var songPanel:FlxSprite = new FlxSprite(40, 100).makeGraphic(720, 540, 0xFF17121F);
		songPanel.alpha = 0.8;
		add(songPanel);
		accentBar = new FlxSprite(40, 100).makeGraphic(6, 540, FlxColor.WHITE);
		add(accentBar);

		var infoPanel:FlxSprite = new FlxSprite(780, 100).makeGraphic(460, 540, 0xFF17121F);
		infoPanel.alpha = 0.8;
		add(infoPanel);
		infoAccent = new FlxSprite(780, 100).makeGraphic(460, 6, FlxColor.WHITE);
		add(infoAccent);

		// The song list is drawn through its own camera, so rows are cut at the edges of the panel
		
		
		
		

		var listCenterY:Float = LIST_Y + LIST_H / 2;
		listHighlight = new FlxSprite(LIST_X + 4, listCenterY - ROW_H / 2 + 3).makeGraphic(LIST_W - 8, ROW_H - 6, FlxColor.WHITE);
		listHighlight.alpha = 0.13;
		
		add(listHighlight);

		// scrollbar
		var scrollTrack:FlxSprite = new FlxSprite(LIST_X + LIST_W + 4, LIST_Y).makeGraphic(4, LIST_H, FlxColor.WHITE);
		scrollTrack.alpha = 0.12;
		add(scrollTrack);
		scrollThumb = new FlxSprite(LIST_X + LIST_W + 4, LIST_Y).makeGraphic(4, 40, FlxColor.WHITE);
		scrollThumb.alpha = 0.7;
		add(scrollThumb);

		// ---------------- song list ----------------
		grpSongs = new FlxTypedGroup<FlxText>();
		add(grpSongs);

		for (i in 0...songs.length)
		{
			var songText:FlxText = new FlxText(0, 0, 520, songs[i].songName.toUpperCase(), 30);
			songText.setFormat(Paths.font('vcr.ttf'), 30, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			songText.borderSize = 2;
			
			// long names shrink to fit instead of running over the info panel
			
			
			grpSongs.add(songText);

			Mods.currentModDirectory = songs[i].folder;
			var icon:HealthIcon = new HealthIcon(songs[i].songCharacter);
			icon.autoAdjustOffset = false;
			icon.scale.set(0.5, 0.5);
			icon.updateHitbox();
			

			// too laggy with a lot of songs, so only the rows near the selection are shown (see updateTexts)
			songText.visible = songText.active = false;
			icon.visible = icon.active = false;

			iconArray.push(icon);
			add(icon);
		}
		WeekData.setDirectoryFromWeek();

		// ---------------- info panel ----------------
		var infoLabel:FlxText = new FlxText(INFO_X, 120, INFO_W, 'SELECTED TRACK', 16);
		infoLabel.setFormat(Paths.font('vcr.ttf'), 16, 0xFFD6C9E8, LEFT);
		add(infoLabel);

		bigIcon = new HealthIcon('face');
		bigIcon.setPosition(INFO_X + 6, 160);
		add(bigIcon);

		selectedSongText = new FlxText(INFO_X + 170, 168, INFO_W - 170, '', 26);
		selectedSongText.setFormat(Paths.font('vcr.ttf'), 26, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		selectedSongText.borderSize = 2;
		add(selectedSongText);

		weekText = new FlxText(INFO_X + 170, 270, INFO_W - 170, '', 16);
		weekText.setFormat(Paths.font('vcr.ttf'), 16, 0xFFD6C9E8, LEFT);
		add(weekText);

		var divider:FlxSprite = new FlxSprite(INFO_X, 348).makeGraphic(INFO_W, 2, FlxColor.WHITE);
		divider.alpha = 0.15;
		add(divider);

		var diffLabel:FlxText = new FlxText(INFO_X, 368, INFO_W, 'DIFFICULTY', 14);
		diffLabel.setFormat(Paths.font('vcr.ttf'), 14, 0xFFD6C9E8, CENTER);
		add(diffLabel);

		diffBG = new FlxSprite(INFO_X + INFO_W / 2 - 140, 392).makeGraphic(280, 46, FlxColor.BLACK);
		diffBG.alpha = 0.4;
		add(diffBG);

		diffText = new FlxText(INFO_X, 402, INFO_W, "", 26);
		diffText.font = Paths.font("vcr.ttf");
		diffText.alignment = CENTER;
		add(diffText);

		scoreText = new FlxText(INFO_X, 470, INFO_W, "", 22);
		scoreText.setFormat(Paths.font("vcr.ttf"), 22, FlxColor.WHITE, CENTER);
		add(scoreText);

		// ---------------- error overlay ----------------
		missingTextBG = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		missingTextBG.alpha = 0.6;
		missingTextBG.visible = false;
		add(missingTextBG);
		
		missingText = new FlxText(50, 0, FlxG.width - 100, '', 24);
		missingText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		missingText.scrollFactor.set();
		missingText.visible = false;
		add(missingText);

		if(curSelected >= songs.length) curSelected = 0;
		bg.color = songs[curSelected].color;
		intendedColor = bg.color;
		lerpSelected = curSelected;

		curDifficulty = Math.round(Math.max(0, Difficulty.defaultList.indexOf(lastDifficultyName)));

		// ---------------- footer ----------------
		bottomBG = new FlxSprite(0, FlxG.height - 42).makeGraphic(FlxG.width, 42, 0xFF17121F);
		bottomBG.alpha = 0.88;
		add(bottomBG);

		var leText:String = Language.getPhrase("freeplay_tip", "Press SPACE to listen to the Song / Press CTRL to open the Gameplay Changers Menu / Press RESET to Reset your Score and Accuracy.");
		bottomString = leText;
		var size:Int = 16;
		bottomText = new FlxText(bottomBG.x + 20, bottomBG.y + 12, FlxG.width - 40, leText, size);
		bottomText.setFormat(Paths.font("vcr.ttf"), size, 0xFFE7DDF0, CENTER);
		bottomText.scrollFactor.set();
		add(bottomText);
		
		player = new MusicPlayer(this);
		add(player);
		
		changeSelection();
		updateTexts();
		super.create();
	}

	override function openSubState(SubState:flixel.FlxSubState)
	{
		// the list lives on its own camera, which would be drawn on top of the substate
		if(listCam != null) listCam.visible = false;
		super.openSubState(SubState);
	}

	override function closeSubState()
	{
		if(listCam != null) listCam.visible = true;
		changeSelection(0, false);
		persistentUpdate = true;
		super.closeSubState();
	}

	function resolveRandom()
	{
		if(player.playingMusic || !songs[curSelected].isRandom || songs.length < 2) return;
		curSelected = FlxG.random.int(1, songs.length - 1);
		changeSelection(0, false);
	}

	public function addSong(songName:String, weekNum:Int, songCharacter:String, color:Int)
	{
		songs.push(new SongMetadata(songName, weekNum, songCharacter, color));
	}

	function weekIsLocked(name:String):Bool
	{
		var leWeek:WeekData = WeekData.weeksLoaded.get(name);
		return (!leWeek.startUnlocked && leWeek.weekBefore.length > 0 && (!StoryMenuState.weekCompleted.exists(leWeek.weekBefore) || !StoryMenuState.weekCompleted.get(leWeek.weekBefore)));
	}

	var instPlaying:Int = -1;
	public static var vocals:FlxSound = null;
	public static var opponentVocals:FlxSound = null;
	var holdTime:Float = 0;

	var stopMusicPlay:Bool = false;
	override function update(elapsed:Float)
	{
		if(WeekData.weeksList.length < 1)
			return;

		if (FlxG.sound.music.volume < 0.7)
			FlxG.sound.music.volume += 0.5 * elapsed;

		lerpScore = Math.floor(FlxMath.lerp(intendedScore, lerpScore, Math.exp(-elapsed * 24)));
		lerpRating = FlxMath.lerp(intendedRating, lerpRating, Math.exp(-elapsed * 12));

		if (Math.abs(lerpScore - intendedScore) <= 10)
			lerpScore = intendedScore;
		if (Math.abs(lerpRating - intendedRating) <= 0.01)
			lerpRating = intendedRating;

		var ratingSplit:Array<String> = Std.string(CoolUtil.floorDecimal(lerpRating * 100, 2)).split('.');
		if(ratingSplit.length < 2) //No decimals, add an empty space
			ratingSplit.push('');
		
		while(ratingSplit[1].length < 2) //Less than 2 decimals in it, add decimals then
			ratingSplit[1] += '0';

		var shiftMult:Int = 1;
		if(FlxG.keys.pressed.SHIFT) shiftMult = 3;

		if (!player.playingMusic)
		{
			scoreText.text = Language.getPhrase('personal_best', 'PERSONAL BEST: {1} ({2}%)', [lerpScore, ratingSplit.join('.')]);
			positionHighscore();
			
			if(songs.length > 1)
			{
				if(FlxG.keys.justPressed.HOME)
				{
					curSelected = 0;
					changeSelection();
					holdTime = 0;	
				}
				else if(FlxG.keys.justPressed.END)
				{
					curSelected = songs.length - 1;
					changeSelection();
					holdTime = 0;	
				}
				if (controls.UI_UP_P)
				{
					changeSelection(-shiftMult);
					holdTime = 0;
				}
				if (controls.UI_DOWN_P)
				{
					changeSelection(shiftMult);
					holdTime = 0;
				}

				if(controls.UI_DOWN || controls.UI_UP)
				{
					var checkLastHold:Int = Math.floor((holdTime - 0.5) * 10);
					holdTime += elapsed;
					var checkNewHold:Int = Math.floor((holdTime - 0.5) * 10);

					if(holdTime > 0.5 && checkNewHold - checkLastHold > 0)
						changeSelection((checkNewHold - checkLastHold) * (controls.UI_UP ? -shiftMult : shiftMult));
				}

				if(FlxG.mouse.wheel != 0)
				{
					FlxG.sound.play(Paths.sound('scrollMenu'), 0.2);
					changeSelection(-shiftMult * FlxG.mouse.wheel, false);
				}
			}

			if (controls.UI_LEFT_P)
			{
				changeDiff(-1);
				_updateSongLastDifficulty();
			}
			else if (controls.UI_RIGHT_P)
			{
				changeDiff(1);
				_updateSongLastDifficulty();
			}
		}

		if (controls.BACK)
		{
			if (player.playingMusic)
			{
				FlxG.sound.music.stop();
				destroyFreeplayVocals();
				FlxG.sound.music.volume = 0;
				instPlaying = -1;

				player.playingMusic = false;
				player.switchPlayMusic();

				FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
				FlxTween.tween(FlxG.sound.music, {volume: 1}, 1);
			}
			else 
			{
				persistentUpdate = false;
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new MainMenuState());
			}
		}

		if(FlxG.keys.justPressed.CONTROL && !player.playingMusic)
		{
			persistentUpdate = false;
			openSubState(new GameplayChangersSubstate());
		}
		else if(FlxG.keys.justPressed.SPACE)
		{
			resolveRandom();
			if(instPlaying != curSelected && !player.playingMusic)
			{
				destroyFreeplayVocals();
				FlxG.sound.music.volume = 0;

				Mods.currentModDirectory = songs[curSelected].folder;
				var poop:String = Highscore.formatSong(songs[curSelected].songName.toLowerCase(), curDifficulty);
				Song.loadFromJson(poop, songs[curSelected].songName.toLowerCase());
				if (PlayState.SONG.needsVoices)
				{
					vocals = new FlxSound();
					try
					{
						var playerVocals:String = getVocalFromCharacter(PlayState.SONG.player1);
						var loadedVocals = Paths.voices(PlayState.SONG.song, (playerVocals != null && playerVocals.length > 0) ? playerVocals : 'Player');
						if(loadedVocals == null) loadedVocals = Paths.voices(PlayState.SONG.song);
						
						if(loadedVocals != null && loadedVocals.length > 0)
						{
							vocals.loadEmbedded(loadedVocals);
							FlxG.sound.list.add(vocals);
							vocals.persist = vocals.looped = true;
							vocals.volume = 0.8;
							vocals.play();
							vocals.pause();
						}
						else vocals = FlxDestroyUtil.destroy(vocals);
					}
					catch(e:Dynamic)
					{
						vocals = FlxDestroyUtil.destroy(vocals);
					}
					
					opponentVocals = new FlxSound();
					try
					{
						//trace('please work...');
						var oppVocals:String = getVocalFromCharacter(PlayState.SONG.player2);
						var loadedVocals = Paths.voices(PlayState.SONG.song, (oppVocals != null && oppVocals.length > 0) ? oppVocals : 'Opponent');
						
						if(loadedVocals != null && loadedVocals.length > 0)
						{
							opponentVocals.loadEmbedded(loadedVocals);
							FlxG.sound.list.add(opponentVocals);
							opponentVocals.persist = opponentVocals.looped = true;
							opponentVocals.volume = 0.8;
							opponentVocals.play();
							opponentVocals.pause();
							//trace('yaaay!!');
						}
						else opponentVocals = FlxDestroyUtil.destroy(opponentVocals);
					}
					catch(e:Dynamic)
					{
						//trace('FUUUCK');
						opponentVocals = FlxDestroyUtil.destroy(opponentVocals);
					}
				}

				FlxG.sound.playMusic(Paths.inst(PlayState.SONG.song), 0.8);
				FlxG.sound.music.pause();
				instPlaying = curSelected;

				player.playingMusic = true;
				player.curTime = 0;
				player.switchPlayMusic();
				player.pauseOrResume(true);
			}
			else if (instPlaying == curSelected && player.playingMusic)
			{
				player.pauseOrResume(!player.playing);
			}
		}
		else if (controls.ACCEPT && !player.playingMusic)
		{
			persistentUpdate = false;
			resolveRandom();
			var songLowercase:String = Paths.formatToSongPath(songs[curSelected].songName);
			var poop:String = Highscore.formatSong(songLowercase, curDifficulty);

			try
			{
				Song.loadFromJson(poop, songLowercase);
				PlayState.isStoryMode = false;
				PlayState.storyDifficulty = curDifficulty;

				trace('CURRENT WEEK: ' + WeekData.getWeekFileName());
			}
			catch(e:haxe.Exception)
			{
				trace('ERROR! ${e.message}');

				var errorStr:String = e.message;
				if(errorStr.contains('There is no TEXT asset with an ID of')) errorStr = 'Missing file: ' + errorStr.substring(errorStr.indexOf(songLowercase), errorStr.length-1); //Missing chart
				else errorStr += '\n\n' + e.stack;

				missingText.text = 'ERROR WHILE LOADING CHART:\n$errorStr';
				missingText.screenCenter(Y);
				missingText.visible = true;
				missingTextBG.visible = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));

				updateTexts(elapsed);
				super.update(elapsed);
				return;
			}

			@:privateAccess
			if(PlayState._lastLoadedModDirectory != Mods.currentModDirectory)
			{
				trace('CHANGED MOD DIRECTORY, RELOADING STUFF');
				Paths.freeGraphicsFromMemory();
			}
			LoadingState.prepareToSong();
			LoadingState.loadAndSwitchState(new PlayState());
			#if !SHOW_LOADING_SCREEN FlxG.sound.music.stop(); #end
			stopMusicPlay = true;

			destroyFreeplayVocals();
			#if (MODS_ALLOWED && DISCORD_ALLOWED)
			DiscordClient.loadModRPC();
			#end
		}
		else if(controls.RESET && !player.playingMusic)
		{
			persistentUpdate = false;
			openSubState(new ResetScoreSubState(songs[curSelected].songName, curDifficulty, songs[curSelected].songCharacter));
			FlxG.sound.play(Paths.sound('scrollMenu'));
		}

		updateTexts(elapsed);
		super.update(elapsed);
	}
	
	function getVocalFromCharacter(char:String)
	{
		try
		{
			var path:String = Paths.getPath('characters/$char.json', TEXT);
			#if MODS_ALLOWED
			var character:Dynamic = Json.parse(File.getContent(path));
			#else
			var character:Dynamic = Json.parse(Assets.getText(path));
			#end
			return character.vocals_file;
		}
		catch (e:Dynamic) {}
		return null;
	}

	public static function destroyFreeplayVocals() {
		if(vocals != null) vocals.stop();
		vocals = FlxDestroyUtil.destroy(vocals);

		if(opponentVocals != null) opponentVocals.stop();
		opponentVocals = FlxDestroyUtil.destroy(opponentVocals);
	}

	function changeDiff(change:Int = 0)
	{
		if (player.playingMusic)
			return;

		curDifficulty = FlxMath.wrap(curDifficulty + change, 0, Difficulty.list.length-1);
		#if !switch
		intendedScore = Highscore.getScore(songs[curSelected].songName, curDifficulty);
		intendedRating = Highscore.getRating(songs[curSelected].songName, curDifficulty);
		#end

		lastDifficultyName = Difficulty.getString(curDifficulty, false);
		var displayDiff:String = Difficulty.getString(curDifficulty);
		if (Difficulty.list.length > 1)
			diffText.text = '< ' + displayDiff.toUpperCase() + ' >';
		else
			diffText.text = displayDiff.toUpperCase();

		positionHighscore();
		missingText.visible = false;
		missingTextBG.visible = false;
	}

	function changeSelection(change:Int = 0, playSound:Bool = true)
	{
		if (player.playingMusic)
			return;

		curSelected = FlxMath.wrap(curSelected + change, 0, songs.length-1);
		_updateSongLastDifficulty();
		if(playSound) FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);

		var newColor:Int = songs[curSelected].color;
		if(newColor != intendedColor)
		{
			intendedColor = newColor;
			FlxTween.cancelTweensOf(bg);
			FlxTween.color(bg, 1, bg.color, intendedColor);
		}

		for (num => item in grpSongs.members)
		{
			var icon:HealthIcon = iconArray[num];
			item.alpha = 0.55;
			icon.alpha = 0.55;
			if (num == curSelected)
			{
				item.alpha = 1;
				icon.alpha = 1;
			}
		}
		
		Mods.currentModDirectory = songs[curSelected].folder;
		PlayState.storyWeek = songs[curSelected].week;
		Difficulty.loadFromWeek();
		
		var savedDiff:String = songs[curSelected].lastDifficulty;
		var lastDiff:Int = Difficulty.list.indexOf(lastDifficultyName);
		if(savedDiff != null && Difficulty.list.contains(savedDiff))
			curDifficulty = Math.round(Math.max(0, Difficulty.list.indexOf(savedDiff)));
		else if(lastDiff > -1)
			curDifficulty = lastDiff;
		else if(Difficulty.list.contains(Difficulty.getDefault()))
			curDifficulty = Math.round(Math.max(0, Difficulty.list.indexOf(Difficulty.getDefault())));
		else
			curDifficulty = 0;

		changeDiff();
		_updateSongLastDifficulty();
		updateSelectedInfo();
	}

	/** Refreshes the right panel (name, week, big icon, counter) for the selected song. */
	function updateSelectedInfo()
	{
		if(selectedSongText == null || songs.length < 1) return;

		var meta:SongMetadata = songs[curSelected];

		var name:String = meta.songName.toUpperCase();
		if(name.length > 42) name = name.substr(0, 39) + '...';
		selectedSongText.text = name;

		var weekName:String = '';
		if(!meta.isRandom && meta.week >= 0 && meta.week < WeekData.weeksList.length)
		{
			var weekFile:WeekData = WeekData.weeksLoaded.get(WeekData.weeksList[meta.week]);
			if(weekFile != null && weekFile.weekName != null) weekName = weekFile.weekName.toUpperCase();
		}
		weekText.text = weekName;

		bigIcon.changeIcon(meta.songCharacter);
		FlxTween.cancelTweensOf(bigIcon.scale);
		bigIcon.scale.set(1.15, 1.15);
		FlxTween.tween(bigIcon.scale, {x: 1, y: 1}, 0.25, {ease: FlxEase.quadOut});

		countText.text = (curSelected + 1) + ' / ' + songs.length;
	}

	inline private function _updateSongLastDifficulty()
		songs[curSelected].lastDifficulty = Difficulty.getString(curDifficulty, false);

	private function positionHighscore()
	{
		// keep both texts centered inside the right panel
		scoreText.x = INFO_X;
		scoreText.fieldWidth = INFO_W;
		diffText.x = INFO_X;
		diffText.fieldWidth = INFO_W;
	}

	var _drawDistance:Int = 2;
	var _lastVisibles:Array<Int> = [];
	public function updateTexts(elapsed:Float = 0.0)
	{
		if(songs.length < 1) return;

		lerpSelected = FlxMath.lerp(curSelected, lerpSelected, Math.exp(-elapsed * 12));
		for (i in _lastVisibles)
		{
			grpSongs.members[i].visible = grpSongs.members[i].active = false;
			iconArray[i].visible = iconArray[i].active = false;
		}
		_lastVisibles = [];

		var listCenterY:Float = LIST_Y + LIST_H / 2;
		var min:Int = Std.int(Math.max(0, Math.floor(lerpSelected) - _drawDistance));
		var max:Int = Std.int(Math.min(songs.length, Math.ceil(lerpSelected) + _drawDistance + 1));
		for (i in min...max)
		{
			var offset:Float = i - lerpSelected;
			var centerY:Float = listCenterY + offset * ROW_H;
			var selectedAmount:Float = Math.max(0, 1 - Math.abs(offset)); // 1 on the selected row, 0 away from it

			var item:FlxText = grpSongs.members[i];
			item.x = LIST_X + 112 + selectedAmount * 14;
			item.y = centerY - item.height / 2;

			var icon:HealthIcon = iconArray[i];
			icon.x = LIST_X + 22 + selectedAmount * 14;
			icon.y = centerY - icon.height / 2;

			// rows outside the panel are cut by listCam, this only skips rows that are far away
			var dist:Float = Math.min(2, Math.abs(offset)); item.alpha = Math.max(0.25, 1 - 0.5 * dist); icon.alpha = item.alpha; item.scale.set(1 - 0.2 * dist, 1 - 0.2 * dist); item.visible = item.active = icon.visible = icon.active = true;
			_lastVisibles.push(i);
		}

		// accent colors follow the (tweened) background color
		accentBar.color = bg.color;
		infoAccent.color = bg.color;

		diffBG.visible = !player.playingMusic;

		// scrollbar
		var thumbH:Float = Math.max(36, Math.min(LIST_H, LIST_H * 6.8 / songs.length));
		scrollThumb.setGraphicSize(4, Std.int(thumbH));
		scrollThumb.updateHitbox();
		var progress:Float = (songs.length > 1) ? (lerpSelected / (songs.length - 1)) : 0;
		scrollThumb.y = LIST_Y + (LIST_H - thumbH) * Math.max(0, Math.min(1, progress));
		scrollThumb.visible = songs.length > 1;
	}

	override function destroy():Void
	{
		if(listCam != null)
		{
			FlxG.cameras.remove(listCam, true);
			listCam = null;
		}
		super.destroy();

		FlxG.autoPause = ClientPrefs.data.autoPause;
		if (!FlxG.sound.music.playing && !stopMusicPlay)
			FlxG.sound.playMusic(Paths.music('freakyMenu'));
	}	
}

class SongMetadata
{
	public var songName:String = "";
	public var week:Int = 0;
	public var songCharacter:String = "";
	public var color:Int = -7179779;
	public var folder:String = "";
	public var lastDifficulty:String = null;
	public var isRandom:Bool = false;

	public function new(song:String, week:Int, songCharacter:String, color:Int)
	{
		this.songName = song;
		this.week = week;
		this.songCharacter = songCharacter;
		this.color = color;
		this.folder = Mods.currentModDirectory;
		if(this.folder == null) this.folder = '';
	}
}
