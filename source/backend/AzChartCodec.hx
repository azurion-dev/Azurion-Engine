package backend;

import haxe.Serializer;
import haxe.Unserializer;
import backend.Song.SwagSong;

/**
 * Native chart-editor format.  This is deliberately not JSON: the payload is
 * Haxe's compact serializer preceded by an Azurion-specific file signature.
 */
class AzChartCodec
{
	public static inline var MAGIC:String = 'AZCHART\x01\n';

	public static function encode(chart:SwagSong):String
	{
		return MAGIC + Serializer.run(chart);
	}

	public static function isAzChart(data:String):Bool
	{
		return data != null && data.indexOf(MAGIC) == 0;
	}

	public static function decode(data:String):SwagSong
	{
		if(!isAzChart(data)) throw 'Not an AZCHART file';
		var chart:SwagSong = cast Unserializer.run(data.substr(MAGIC.length));
		if(chart == null || chart.song == null || chart.notes == null)
			throw 'Invalid AZCHART data';
		if(chart.events == null) chart.events = [];
		return chart;
	}
}
