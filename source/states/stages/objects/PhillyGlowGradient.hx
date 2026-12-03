package states.stages.objects;

class PhillyGlowGradient extends FlxSprite
{
	public var originalY:Float;
	public var originalHeight:Int = 400;
	public var intendedAlpha:Float = 1;
	public var riseSpeed:Float = 420; // pixels per second the glow climbs
	public function new(x:Float, y:Float)
	{
		super(x, y);
		originalY = y;

		loadGraphic(Paths.image('stages/philly/gradient')); //This shit was refusing to properly load FlxGradient so fuck it
		scrollFactor.set(0, 0.75);
		setGraphicSize(2000, originalHeight);
		updateHitbox();
		antialiasing = ClientPrefs.data.antialiasing;
	}

	override function update(elapsed:Float)
	{
		// while the glow is on, it keeps climbing from the bottom and starts again below when it leaves the top
		if(visible)
		{
			alpha = intendedAlpha;
			y -= riseSpeed * elapsed;
			if(y < originalY - originalHeight)
				y = originalY + originalHeight * 0.5;
		}

		super.update(elapsed);
	}

	public function bop()
	{
		setGraphicSize(2000, originalHeight);
		updateHitbox();
		y = originalY + originalHeight * 0.5; // restart from the bottom half
		alpha = intendedAlpha;
	}
}
