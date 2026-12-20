// Server: frees a roaming AI vehicle that gets wedged, e.g. turning in a narrow street.
// Checked every 20 s. After 60 s without moving it gets its waypoint re-issued; if it is still stuck
// 60 s later and no player is within 300 m (so nobody sees it jump), it is put on a nearby road.
// A vehicle in COMBAT is left alone: standing still and shooting is fine. Stops once the vehicle is dead,
// immobile or has no driver.
params ["_veh"];
if (isNull _veh) exitWith {};
_veh setVariable ["spo_watchdog_lastPos", getPosASL _veh];
_veh setVariable ["spo_watchdog_stuckChecks", 0];
[{
	params ["_veh", "_handle"];
	if (!alive _veh || {!canMove _veh} || {!alive driver _veh}) exitWith {
		[_handle] call CBA_fnc_removePerFrameHandler;
	};
	private _grp = group driver _veh;
	private _lastPos = _veh getVariable ["spo_watchdog_lastPos", getPosASL _veh];
	_veh setVariable ["spo_watchdog_lastPos", getPosASL _veh];
	if (behaviour driver _veh == "COMBAT" || {(_lastPos distance (getPosASL _veh)) > 5}) exitWith {
		_veh setVariable ["spo_watchdog_stuckChecks", 0];
	};
	private _checks = (_veh getVariable ["spo_watchdog_stuckChecks", 0]) + 1;
	_veh setVariable ["spo_watchdog_stuckChecks", _checks];
	if (_checks == 3) exitWith {
		["Vehicle stuck, re-issuing its waypoint"] call spo_fnc_log;
		_grp setCurrentWaypoint [_grp, currentWaypoint _grp];
	};
	if (_checks < 6) exitWith {};
	_veh setVariable ["spo_watchdog_stuckChecks", 3];
	if ((allPlayers findIf {side _x == blufor && {(_x distance _veh) < 300}}) != -1) exitWith {};
	private _roads = ((getPos _veh) nearRoads 150) select {(_x distance2D _veh) > 25 && {isOnRoad getPos _x}};
	if (_roads isEqualTo []) exitWith {};
	private _pos = (getPos (selectRandom _roads)) findEmptyPosition [0, 25, typeOf _veh];
	if (_pos isEqualTo []) exitWith {};
	["Vehicle stuck, moving it to a nearby road"] call spo_fnc_log;
	_veh setVelocity [0, 0, 0];
	_veh setPos _pos;
	_grp setCurrentWaypoint [_grp, currentWaypoint _grp];
}, 20, _veh] call CBA_fnc_addPerFrameHandler;
