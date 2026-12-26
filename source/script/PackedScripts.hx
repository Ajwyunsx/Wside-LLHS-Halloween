package script;

import haxe.Resource;
import haxe.io.Path;

using StringTools;

class PackedScripts
{
	public static final extensions = ['hx', 'hscript', 'hsc', 'hxs'];

	#if !plain_hscript
	public static inline var KEY_RESOURCE = 'wside-script-key';
	public static inline var ENTRY_PREFIX = 'wside-script/';

	public static function readText(path:String):Null<String>
	{
		if (!extensions.contains(Path.extension(path)))
			return null;
		path = Path.normalize(path);
		var data = Resource.getBytes(ENTRY_PREFIX + path);
		if (data == null)
			return null;
		var key = Resource.getBytes(KEY_RESOURCE);
		if (key == null || key.length != PackedScriptCipher.KEY_SIZE)
			throw 'Packaged script key is missing';
		return PackedScriptCipher.decrypt(key, path, data).toString();
	}

	public static function addEntries(directory:String, recursive:Bool, files:Array<String>):Void
	{
		var prefix = ENTRY_PREFIX + Path.normalize(directory) + '/';
		for (name in Resource.listNames())
		{
			if (!name.startsWith(prefix) || (!recursive && name.substr(prefix.length).contains('/')))
				continue;
			var path = name.substr(ENTRY_PREFIX.length);
			if (!files.contains(path))
				files.push(path);
		}
	}
	#end
}
