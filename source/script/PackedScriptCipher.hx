package script;

import com.hurlant.crypto.symmetric.AESKey;
import com.hurlant.crypto.symmetric.mode.CBCMode;
import com.hurlant.util.ByteArray;
import haxe.crypto.Hmac;
import haxe.io.Bytes;
import haxe.io.BytesOutput;

/** RFC 7518 A128CBC-HS256. Each entry is stored as IV, ciphertext, and tag. */
class PackedScriptCipher
{
	public static inline var KEY_SIZE = 32;
	public static inline var IV_SIZE = 16;
	static inline var TAG_SIZE = 16;

	public static function encrypt(key:Bytes, iv:Bytes, path:String, plaintext:Bytes):Bytes
	{
		var cipher = makeCipher(key, iv);
		var data = ByteArray.fromBytes(plaintext);
		cipher.encrypt(data);

		var packet = new BytesOutput();
		packet.write(iv);
		packet.write(data.getBytes());
		var body = packet.getBytes();
		var result = new BytesOutput();
		result.write(body);
		result.write(makeTag(key, path, body));
		return result.getBytes();
	}

	public static function decrypt(key:Bytes, path:String, packet:Bytes):Bytes
	{
		var bodyLength = packet.length - TAG_SIZE;
		var ciphertextLength = bodyLength - IV_SIZE;
		if (ciphertextLength <= 0 || ciphertextLength % IV_SIZE != 0)
			throw 'Invalid packaged script: ' + path;

		var expected = makeTag(key, path, packet.sub(0, bodyLength));
		var mismatch = 0;
		for (i in 0...TAG_SIZE)
			mismatch |= expected.get(i) ^ packet.get(bodyLength + i);
		if (mismatch != 0)
			throw 'Invalid packaged script: ' + path;

		var cipher = makeCipher(key, packet.sub(0, IV_SIZE));
		var data = ByteArray.fromBytes(packet.sub(IV_SIZE, ciphertextLength));
		cipher.decrypt(data);
		return data.getBytes();
	}

	static function makeCipher(key:Bytes, iv:Bytes):CBCMode
	{
		var cipher = new CBCMode(new AESKey(ByteArray.fromBytes(key.sub(16, 16))));
		cipher.IV = ByteArray.fromBytes(iv);
		return cipher;
	}

	static function makeTag(key:Bytes, path:String, body:Bytes):Bytes
	{
		var aad = Bytes.ofString(path);
		var message = new BytesOutput();
		message.bigEndian = true;
		message.write(aad);
		message.write(body);
		message.writeInt32(0);
		message.writeInt32(aad.length * 8);
		return new Hmac(SHA256).make(key.sub(0, 16), message.getBytes()).sub(0, TAG_SIZE);
	}
}
