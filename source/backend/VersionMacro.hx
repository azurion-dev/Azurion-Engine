package backend;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import sys.FileSystem;
import sys.io.File;
#end

/**
 * Le o `gitVersion.json` da raiz do projeto em tempo de COMPILACAO e embute o conteudo no jogo.
 * Assim a versao/commit locais vem sempre do mesmo arquivo que e publicado no GitHub.
 * Se editar o gitVersion.json, recompile o jogo para a mudanca entrar no build.
 */
class VersionMacro
{
	public static macro function readLocal():Expr
	{
		var content:String = '{"version":"0.0.0","commit":"unknown"}';

		var candidates:Array<String> = ['gitVersion.json'];
		try {
			candidates.unshift(Context.resolvePath('../gitVersion.json'));
		} catch (e:Dynamic) {}

		for (path in candidates)
		{
			try {
				if (FileSystem.exists(path))
				{
					content = File.getContent(path);
					break;
				}
			} catch (e:Dynamic) {}
		}

		return macro $v{content};
	}
}
