///|
/// Returns the fixed typed spreadsheet scenario as JSON for JavaScript tests or
/// external demos that want the MoonBit-computed data without mounting Rabbita.
#export_name("typed_spreadsheet_scenario_json")
pub fn typed_spreadsheet_scenario_json() -> String {
  @demo.fixed_scenario_json()
}
