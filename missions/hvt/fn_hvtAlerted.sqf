// State machine condition: players are right at the building, or the HVT's group is in combat with an enemy close by.
// Gunfire elsewhere in the AO puts every group in COMBAT, so COMBAT alone would make him run at the first shot.
private _hvt = _this getVariable ["spo_hvt", objNull];
alive _hvt && {
	((units blufor) inAreaArray [getPos _hvt, 35, 35, 0, false]) isNotEqualTo [] ||
	{behaviour _hvt == "COMBAT" && {
		private _enemy = _hvt findNearestEnemy _hvt;
		!isNull _enemy && {(_enemy distance _hvt) < 200}
	}}
}
