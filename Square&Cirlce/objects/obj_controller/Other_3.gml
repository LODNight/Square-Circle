/// @desc Flush unfinished run telemetry safely when the application closes
if (variable_instance_exists(id, "telemetry") && is_struct(telemetry) && !telemetry.logged) {
    if (telemetry.total_rolls > 0 || wave > 1) {
        var _syn = (variable_instance_exists(id, "team_mods") && is_struct(team_mods)) ? team_mods.active_synergies : undefined;
        scr_telemetry_flush_run(telemetry, "exit", wave, endless_mode, lives_left, gold, squad, _syn);
    }
}
