package script;

#if macro
import haxe.crypto.Base64;
import haxe.io.Bytes;
import haxe.io.Path;
import haxe.macro.Context;
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;

private typedef ScriptEntry =
{
	var source:String;
	var path:String;
}

class PackScripts
{
	public static function pack():Void
	{
		var entries:Array<ScriptEntry> = [];
		collect('assets/preload', 'assets', entries);
		collect('assets/scripts', 'assets/scripts', entries);
		if (entries.length == 0)
			Context.fatalError('No HScript sources found in the project assets.', Context.currentPos());

		var entropy = randomBytes(PackedScriptCipher.KEY_SIZE + PackedScriptCipher.IV_SIZE * entries.length);
		var key = entropy.sub(0, PackedScriptCipher.KEY_SIZE);
		Context.addResource(PackedScripts.KEY_RESOURCE, key);
		for (i in 0...entries.length)
		{
			var entry = entries[i];
			var iv = entropy.sub(PackedScriptCipher.KEY_SIZE + PackedScriptCipher.IV_SIZE * i, PackedScriptCipher.IV_SIZE);
			var source = File.getBytes(entry.source);
			Context.addResource(PackedScripts.ENTRY_PREFIX + entry.path, PackedScriptCipher.encrypt(key, iv, entry.path, source));
		}
	}

	static function collect(directory:String, destination:String, entries:Array<ScriptEntry>):Void
	{
		var files = FileSystem.readDirectory(directory);
		files.sort(Reflect.compare);
		for (file in files)
		{
			var source = Path.join([directory, file]);
			var path = Path.join([destination, file]);
			if (FileSystem.isDirectory(source))
				collect(source, path, entries);
			else if (PackedScripts.extensions.contains(Path.extension(file)))
				entries.push({source: source, path: path});
		}
	}

	static function randomBytes(count:Int):Bytes
	{
		if (Sys.systemName() != 'Windows')
		{
			var input = File.read('/dev/urandom', true);
			var bytes = input.read(count);
			input.close();
			return bytes;
		}

		var command = "[byte[]] $bytes = New-Object byte[] " + count
			+ "; $rng = [Security.Cryptography.RandomNumberGenerator]::Create(); $rng.GetBytes($bytes);"
			+ " $rng.Dispose(); [Convert]::ToBase64String($bytes)";
		var process = new Process('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', command]);
		var output = process.stdout.readAll().toString();
		var status = process.exitCode();
		process.close();
		if (status != 0)
			Context.fatalError('Failed to generate script packaging entropy.', Context.currentPos());
		var bytes = Base64.decode(StringTools.trim(output));
		if (bytes.length != count)
			Context.fatalError('Script packaging entropy has an unexpected length.', Context.currentPos());
		return bytes;
	}
}
#end
