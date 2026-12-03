package backend;

import haxe.Json;
import lime.app.Application;

typedef VersionInfo =
{
	var version:String;
	@:optional var commit:String;
	@:optional var message:String;
}

class UpdateInfo
{
	public static final versionUrl:String = "https://raw.githubusercontent.com/azurion-dev/Azurion-Engine/main/gitVersion.json";
	public static final releasesUrl:String = "https://github.com/azurion-dev/Azurion-Engine/releases";

	/** Versao/commit embutidos no jogo (vem do gitVersion.json no momento da compilacao). */
	public static var local(get, never):VersionInfo;
	static var _local:VersionInfo = null;
	static function get_local():VersionInfo
	{
		if (_local == null)
		{
			try {
				_local = Json.parse(VersionMacro.readLocal());
			} catch (e:Dynamic) {
				trace('could not parse local gitVersion.json: $e');
			}
			if (_local == null || _local.version == null)
				_local = {version: '0.0.0', commit: 'unknown'};
		}
		return _local;
	}

	/** Versao/commit publicados no GitHub. Fica null ate a checagem terminar (ou se falhar). */
	public static var remote:VersionInfo = null;

	/** true quando a checagem terminou (com sucesso ou nao). */
	public static var checked:Bool = false;
	static var checking:Bool = false;

	public static var outdated(get, never):Bool;
	static function get_outdated():Bool
	{
		if (remote == null) return false;
		if (remote.version != local.version) return true;

		var rc:String = shortCommit(remote);
		var lc:String = shortCommit(local);
		return rc != '' && lc != '' && rc != lc;
	}

	/** Inicia a checagem em segundo plano (nao trava o jogo). Respeita a opcao "Check for Updates". */
	public static function check():Void
	{
		#if sys
		if (checked || checking || !ClientPrefs.data.checkForUpdates) return;
		checking = true;

		sys.thread.Thread.create(function()
		{
			var http = new haxe.Http(versionUrl);
			http.onData = function(data:String)
			{
				try {
					var info:VersionInfo = Json.parse(data);
					if (info != null && info.version != null)
						remote = info;
				} catch (e:Dynamic) {
					trace('invalid gitVersion.json online: $e');
				}
			}
			http.onError = function(error:String) trace('update check error: $error');
			http.request();

			checking = false;
			checked = true;
			trace('version online: ${remote != null ? describe(remote) : "unknown"}, your version: ${describe(local)}');
		});
		#end
	}

	public static function shortCommit(info:VersionInfo):String
	{
		if (info == null || info.commit == null) return '';
		var c:String = StringTools.trim(info.commit);
		return c.length > 7 ? c.substr(0, 7) : c;
	}

	/** Ex: "v0.1.0 (abc1234)" */
	public static function describe(info:VersionInfo):String
	{
		var text:String = 'v' + info.version;
		var c:String = shortCommit(info);
		if (c != '') text += ' ($c)';
		return text;
	}

	static var baseTitle:String = null;

	/** Se estiver desatualizado, avisa no titulo da janela (independente do popup do menu). */
	public static function applyWindowTitle():Void
	{
		var window = Application.current != null ? Application.current.window : null;
		if (window == null) return;

		if (baseTitle == null) baseTitle = window.title;
		window.title = outdated
			? '$baseTitle - Upgrade needed: ${describe(local)} -> ${describe(remote)}'
			: baseTitle;
	}
}
