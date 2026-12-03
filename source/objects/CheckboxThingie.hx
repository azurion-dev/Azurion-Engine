package objects;

class CheckboxThingie extends FlxSprite
{
	public var sprTracker:FlxSprite;
	public var daValue(default, set):Bool;
	public var copyAlpha:Bool = true;
	public var offsetX:Float = 0;
	public var offsetY:Float = 0;
	// 1 = original size (0.9 graphic scale); smaller values shrink the checkbox and its offsets together
	public var sizeRatio:Float = 1;
	public function new(x:Float = 0, y:Float = 0, ?checked = false, ?size:Float = 0.9) {
		super(x, y);
		sizeRatio = size / 0.9;

		frames = Paths.getSparrowAtlas('checkboxanim');
		animation.addByPrefix("unchecked", "checkbox0", 24, false);
		animation.addByPrefix("unchecking", "checkbox anim reverse", 24, false);
		animation.addByPrefix("checking", "checkbox anim0", 24, false);
		animation.addByPrefix("checked", "checkbox finish", 24, false);

		antialiasing = ClientPrefs.data.antialiasing;
		setGraphicSize(Std.int(size * width));
		updateHitbox();

		animationFinished(checked ? 'checking' : 'unchecking');
		animation.finishCallback = animationFinished;
		daValue = checked;
	}

	override function update(elapsed:Float) {
		if (sprTracker != null) {
			setPosition(sprTracker.x - 130 * sizeRatio + offsetX, sprTracker.y + 30 * sizeRatio + offsetY);
			if(copyAlpha) {
				alpha = sprTracker.alpha;
			}
		}
		super.update(elapsed);
	}

	private function set_daValue(check:Bool):Bool {
		if(check) {
			if(animation.curAnim.name != 'checked' && animation.curAnim.name != 'checking') {
				animation.play('checking', true);
				offset.set(34 * sizeRatio, 25 * sizeRatio);
			}
		} else if(animation.curAnim.name != 'unchecked' && animation.curAnim.name != 'unchecking') {
			animation.play("unchecking", true);
			offset.set(25 * sizeRatio, 28 * sizeRatio);
		}
		return check;
	}

	private function animationFinished(name:String)
	{
		switch(name)
		{
			case 'checking':
				animation.play('checked', true);
				offset.set(3 * sizeRatio, 12 * sizeRatio);

			case 'unchecking':
				animation.play('unchecked', true);
				offset.set(0, 2 * sizeRatio);
		}
	}
}