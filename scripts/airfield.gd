class_name AirfieldDresser
extends RefCounted

var host: Node3D

const FENCE := "res://assets/models/tevy/temporary-mesh-fence-panel.glb"
const MESH_FENCE := "res://assets/models/tevy/corrugated-sheet-barricade-fence.glb"
const SHEET_FENCE := "res://assets/models/tevy/corrugated-sheet-barricade-fence.glb"

func dress() -> void:
	_buildings()
	_settlement()
	_outskirts()
	_districts()
	_wrecks()
	_props()
	_start_clutter()
	_fences()
	_cliffs()
	_fuel_road()
	_basin_watch()
	_sight_fill()
	_ruin_belts()
	_waste_fill()
	_ash_belts()
	_broken_airfield()
	_vegetation()
	_rim_yards()
	_near_fill()
	_ruin_front()
	_outer_belt()
	_far_rim()
	_yard_thicken()
	_broken_strip()
	_hollow_fill()
	_hangar_ruin()
	_widened_rim()
	_basin_rim()
	_spawn_scatter()
	_near_districts()
	_outer_waste()
	_outer_sprawl()
	_widened_sprawl()
	_start_landmarks()
	_postapoc_thicken()
	_ruined_plateau()
	_outer_rim()
	_plateau_sprawl()
	_ash_yards()
	_basin_rim_fill()
	_plateau_ruin_fill()

func _buildings() -> void:
	_place("res://assets/models/tevy/abandoned-fuel-station.glb", Vector3(-46.0, 0.0, 2.0), 90.0, Vector3(21.0, 6.6, 13.0))
	_place("res://assets/models/tevy/abandoned-warehouse.glb", Vector3(78.0, 0.0, -148.0), -18.0, Vector3(22.0, 9.6, 31.0))
	_place("res://assets/models/airfield/ruined_hangar.glb", Vector3(-92.0, 0.0, -168.0), 16.0, Vector3(14.2, 5.2, 10.4), true)
	_plinth(Vector3(-92.0, 0.0, -168.0), Vector3(15.2, 1.4, 11.4), 16.0)
	_place("res://assets/models/airfield/fuel_shelter.glb", Vector3(-64.0, 0.0, -28.0), 12.0, Vector3(8.8, 3.9, 5.6), true)
	_place("res://assets/models/tevy/radio-mast-camp.glb", Vector3(-86.0, 0.0, -62.0), 25.0, Vector3(12.6, 16.8, 11.0))
	_place("res://assets/models/airfield/radio_mast.glb", Vector3(118.0, 0.0, -248.0), 0.0, Vector3(3.0, 17.4, 3.0))
	_place("res://assets/models/tevy/cold-war-bunker-stair-down.glb", Vector3(96.0, 0.0, 18.0), 200.0, Vector3(4.2, 3.2, 4.2))
	_place("res://assets/models/tevy/cold-war-bunker-stair-down.glb", Vector3(-128.0, 0.0, 64.0), 40.0, Vector3(4.2, 3.2, 4.2))
	_place("res://assets/models/airfield/dispatcher_shack.glb", Vector3(148.0, 0.0, 96.0), 200.0, Vector3(7.4, 3.4, 5.6), true)
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-22.0, 0.0, 54.0), 80.0, Vector3(5.6, 3.4, 6.8))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(58.0, 0.0, -42.0), 96.0, Vector3(16.0, 9.0, 12.0))
	_place("res://assets/models/tevy/scrap-wall-lookout.glb", Vector3(118.0, 0.0, 86.0), 200.0, Vector3(5.0, 6.0, 5.0))
	_place("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-168.0, 0.0, 108.0), 28.0, Vector3(22.0, 13.4, 18.0))
	_place("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(156.0, 0.0, 118.0), -16.0, Vector3(22.0, 13.4, 18.0))
	_place("res://assets/models/tevy/abandoned-warehouse.glb", Vector3(-142.0, 0.0, -248.0), 22.0, Vector3(22.0, 9.6, 31.0))
	_place("res://assets/models/tevy/radio-mast-camp.glb", Vector3(148.0, 0.0, -310.0), -30.0, Vector3(12.6, 16.8, 11.0))
	_place("res://assets/models/airfield/rust_container.glb", Vector3(522.0, 0.0, -32.0), 70.0, Vector3(2.5, 2.6, 6.1), true)
	_place("res://assets/models/airfield/rust_container.glb", Vector3(525.4, 0.0, -28.6), 58.0, Vector3(2.5, 2.6, 6.1), true)
	_place("res://assets/models/airfield/rust_container.glb", Vector3(96.0, 0.0, -176.0), 12.0, Vector3(2.5, 2.6, 6.1), true)
	_place("res://assets/models/airfield/rust_container.glb", Vector3(99.4, 0.0, -171.2), 96.0, Vector3(2.5, 2.6, 6.1), true)
	_place("res://assets/models/airfield/rust_container.glb", Vector3(-72.0, 0.0, -150.0), 8.0, Vector3(2.5, 2.6, 6.1), true)
	_place("res://assets/models/airfield/rust_container.glb", Vector3(102.0, 0.0, -210.0), 74.0, Vector3(2.5, 2.6, 6.1), true)
	_place("res://assets/models/airfield/rust_container.glb", Vector3(-40.0, 0.0, 96.0), 18.0, Vector3(2.5, 2.6, 6.1), true)

func _settlement() -> void:
	_place("res://assets/models/tevy/workshop-building.glb", Vector3(-72.0, 0.0, 36.0), 18.0, Vector3(17.0, 8.0, 15.0))
	_place("res://assets/models/tevy/water-tower.glb", Vector3(168.0, 0.1, -86.0), 12.0, Vector3(6.0, 8.0, 9.5))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-34.0, 0.05, -96.0), 200.0, Vector3(4.6, 10.2, 5.2))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(-210.0, 0.0, -70.0), 8.0, Vector3(42.0, 10.6, 30.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(198.0, 0.0, -210.0), -24.0, Vector3(26.0, 12.4, 46.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(-230.0, 0.0, 190.0), 16.0, Vector3(54.0, 32.0, 39.0))
	_place_weathered("res://assets/models/tevy/truck-stop-canopy.glb", Vector3(118.0, 0.06, 86.0), 8.0, Vector3(33.0, 6.8, 19.0))
	_place("res://assets/models/tevy/timber-sandbag-bunker.glb", Vector3(52.0, 0.0, 92.0), 190.0, Vector3(4.2, 2.2, 5.2))
	_place("res://assets/models/tevy/timber-sandbag-bunker.glb", Vector3(-48.0, 0.0, -140.0), 20.0, Vector3(4.2, 2.2, 5.2))
	_place("res://assets/models/tevy/cold-war-bunker-blast-door.glb", Vector3(-128.0, 0.4, -300.0), 12.0, Vector3(4.2, 4.0, 4.2))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-154.0, 0.06, 92.0), 40.0, Vector3(5.6, 3.4, 6.8))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(142.0, 0.06, 102.0), 210.0, Vector3(5.6, 3.4, 6.8))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-188.0, 0.06, -48.0), 70.0, Vector3(5.6, 3.4, 6.8))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(186.0, 0.0, -188.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place("res://assets/models/tevy/lattice-tv-tower.glb", Vector3(168.0, 0.0, -340.0), 0.0, Vector3(8.0, 30.0, 8.0))
	_place("res://assets/models/tevy/shipping-container-20ft.glb", Vector3(-62.0, 0.0, -18.0), 28.0, Vector3(2.6, 2.7, 6.2))
	_place("res://assets/models/tevy/shipping-container-40ft.glb", Vector3(74.0, 0.0, -46.0), 96.0, Vector3(2.6, 2.7, 12.3))
	_place("res://assets/models/tevy/container-stack-40-ft-two-high.glb", Vector3(-78.0, 0.0, -88.0), 18.0, Vector3(5.4, 5.3, 12.3))
	_place("res://assets/models/tevy/shipping-container-20ft.glb", Vector3(86.0, 0.0, -132.0), 18.0, Vector3(2.6, 2.7, 6.2))
	_place("res://assets/models/tevy/shipping-container-40ft.glb", Vector3(-96.0, 0.0, 18.0), 80.0, Vector3(2.6, 2.7, 12.3))
	_place("res://assets/models/tevy/container-stack-40-ft-two-high.glb", Vector3(168.0, 0.0, -188.0), 70.0, Vector3(5.4, 5.3, 12.3))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(58.0, 0.0, -22.0), 108.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/rain-water-collector.glb", Vector3(-58.0, 0.05, 28.0), 20.0, Vector3(2.9, 2.2, 2.9))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(48.0, 0.0, -64.0), 16.0, Vector3(6.2, 2.4, 5.8))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(-286.0, 0.0, -430.0), 14.0, Vector3(36.0, 10.0, 26.0))
	_place("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-318.0, 0.0, -392.0), 40.0, Vector3(22.0, 13.4, 18.0))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-262.0, 0.06, -404.0), 80.0, Vector3(5.6, 3.4, 6.8))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-248.0, 0.06, -448.0), 200.0, Vector3(5.6, 3.4, 6.8))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-300.0, 0.0, -456.0), 8.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/scrap-wall-gate.glb", Vector3(-274.0, 0.0, -458.0), 8.0, Vector3(6.0, 3.4, 1.4))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-250.0, 0.05, -418.0), 20.0, Vector3(4.6, 10.2, 5.2))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(268.0, 0.0, 46.0), -12.0, Vector3(26.0, 12.4, 46.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(286.0, 0.0, 72.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(248.0, 0.0, 28.0), 90.0, Vector3(10.0, 2.4, 2.2))
	_place("res://assets/models/tevy/dumpster.glb", Vector3(244.0, 0.0, 62.0), 18.0, Vector3(2.2, 1.6, 1.4))
	_place("res://assets/models/tevy/burn-barrel.glb", Vector3(252.0, 0.0, 68.0), 0.0, Vector3(0.8, 1.2, 0.8))
	_place("res://assets/models/tevy/container-stack-40-ft-two-high.glb", Vector3(292.0, 0.0, 18.0), 8.0, Vector3(5.4, 5.3, 12.3))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(-96.0, 0.0, 390.0), 8.0, Vector3(40.0, 24.0, 30.0))
	_place("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(-70.0, 0.0, 368.0), 70.0, Vector3(3.3, 3.0, 7.5))
	_place("res://assets/models/tevy/cold-war-bunker-blast-door.glb", Vector3(310.0, 0.4, -430.0), -20.0, Vector3(4.2, 4.0, 4.2))
	_place("res://assets/models/tevy/timber-sandbag-bunker.glb", Vector3(298.0, 0.0, -412.0), 40.0, Vector3(4.2, 2.2, 5.2))
	_place("res://assets/models/tevy/radio-mast-camp.glb", Vector3(-340.0, 0.0, 80.0), 30.0, Vector3(12.6, 16.8, 11.0))
	_place("res://assets/models/tevy/concrete-utility-pole.glb", Vector3(-40.0, 0.0, -180.0), 0.0, Vector3(0.6, 8.0, 0.6))
	_place("res://assets/models/tevy/concrete-utility-pole.glb", Vector3(-40.0, 0.0, -230.0), 0.0, Vector3(0.6, 8.0, 0.6))
	_place("res://assets/models/tevy/transformer-utility-pole.glb", Vector3(52.0, 0.0, -200.0), 12.0, Vector3(1.2, 8.4, 1.2))
	_place("res://assets/models/tevy/guardrail-section.glb", Vector3(16.0, 0.0, -320.0), 90.0, Vector3(0.4, 1.0, 4.0))
	_place("res://assets/models/tevy/guardrail-section.glb", Vector3(16.0, 0.0, -328.0), 90.0, Vector3(0.4, 1.0, 4.0))
	_place("res://assets/models/tevy/tyre-stack.glb", Vector3(-44.0, 0.0, 22.0), 10.0, Vector3(1.4, 1.6, 1.4))
	_place("res://assets/models/tevy/steel-drum-red.glb", Vector3(-50.0, 0.0, 18.0), 0.0, Vector3(0.7, 1.1, 0.7))
	_place("res://assets/models/tevy/steel-drum.glb", Vector3(-51.2, 0.0, 19.1), 20.0, Vector3(0.7, 1.1, 0.7))
	_place("res://assets/models/tevy/car-door-shield-barricade.glb", Vector3(18.0, 0.0, -110.0), 80.0, Vector3(2.4, 1.6, 0.6))
	_place("res://assets/models/tevy/tyre-and-pallet-barricade.glb", Vector3(-18.0, 0.0, -130.0), 10.0, Vector3(2.8, 1.5, 1.2))
	_place("res://assets/models/tevy/pine-supply-crate-broken.glb", Vector3(-80.0, 0.0, 48.0), 25.0, Vector3(1.4, 1.0, 1.2))
	_place("res://assets/models/tevy/rock-outcrop.glb", Vector3(120.0, 0.0, 40.0), 40.0, Vector3(2.4, 1.4, 2.0))
	_place("res://assets/models/tevy/rock-outcrop.glb", Vector3(-160.0, 0.2, -80.0), 15.0, Vector3(6.0, 3.0, 5.0))
	_place("res://assets/models/tevy/rock-outcrop.glb", Vector3(140.0, 0.0, -40.0), 70.0, Vector3(3.2, 1.6, 2.8))
	_place("res://assets/models/tevy/tree-stump.glb", Vector3(-70.0, 0.0, -20.0), 0.0, Vector3(1.2, 0.8, 1.2))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-300.0, 0.0, 40.0), 100.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(240.0, 0.0, -360.0), 30.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(-180.0, 0.0, 300.0), 50.0, Vector3(3.1, 1.8, 4.8))

func _outskirts() -> void:
	_place_weathered("res://assets/models/tevy/gas-tanks.glb", Vector3(-430.0, 0.0, -180.0), 18.0, Vector3(28.0, 14.0, 18.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-404.0, 0.0, -158.0), 30.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/rubble-pile-set.glb", Vector3(-448.0, 0.0, -196.0), 70.0, Vector3(12.0, 3.0, 8.0))
	_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(-412.0, 0.0, -204.0), 80.0, Vector3(10.0, 2.4, 2.2))
	_place("res://assets/models/tevy/burn-barrel.glb", Vector3(-408.0, 0.0, -172.0), 0.0, Vector3(0.8, 1.2, 0.8))
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(390.0, 0.0, 280.0), -16.0, Vector3(24.0, 18.0, 18.0))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(368.0, 0.0, 258.0), 40.0, Vector3(6.0, 2.0, 6.0))
	_place("res://assets/models/tevy/barricade-set.glb", Vector3(362.0, 0.0, 292.0), 12.0, Vector3(18.0, 3.0, 2.4))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(360.0, 0.0, -540.0), 8.0, Vector3(4.0, 4.6, 20.0))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(366.0, 0.0, -562.0), 6.0, Vector3(4.0, 4.6, 20.0))
	_place("res://assets/models/tevy/rubble-heap-small.glb", Vector3(348.0, 0.0, -528.0), 20.0, Vector3(4.0, 1.2, 4.0))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-448.0, 0.0, 258.0), 8.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-440.0, 0.0, 258.6), 6.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/scrap-wall-gate.glb", Vector3(-432.0, 0.0, 260.0), 4.0, Vector3(6.0, 3.4, 1.4))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-456.0, 0.05, 276.0), 20.0, Vector3(4.6, 10.2, 5.2))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-440.0, 0.06, 278.0), 200.0, Vector3(5.6, 3.4, 6.8))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-428.0, 0.06, 286.0), 160.0, Vector3(5.6, 3.4, 6.8))
	_place("res://assets/models/tevy/burn-barrel.glb", Vector3(-434.0, 0.0, 268.0), 0.0, Vector3(1.0, 0.2, 1.0))
	_place("res://assets/models/tevy/abandoned-hospital-set.glb", Vector3(-214.0, 0.0, 176.0), 16.0, Vector3(8.0, 2.0, 2.2))
	_place("res://assets/models/tevy/wooden-pallet-grey.glb", Vector3(-78.0, 0.0, 44.0), 20.0, Vector3(1.2, 0.2, 0.8))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(-186.0, 0.0, 96.0), 25.0, Vector3(6.0, 2.0, 6.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(214.0, 0.0, -188.0), 50.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/fallen-log.glb", Vector3(-120.0, 0.0, -40.0), 30.0, Vector3(6.0, 0.6, 0.8))
	_place("res://assets/models/tevy/fallen-log.glb", Vector3(96.0, 0.0, 48.0), 110.0, Vector3(6.0, 0.6, 0.8))
	_place("res://assets/models/tevy/barricade-set.glb", Vector3(-24.0, 0.0, -250.0), 90.0, Vector3(18.0, 3.0, 2.4))
	_place("res://assets/models/tevy/rubble-heap-small.glb", Vector3(19.5, 0.0, -96.0), 10.0, Vector3(3.6, 1.0, 3.6))
	_place("res://assets/models/tevy/rubble-heap-small.glb", Vector3(-16.8, 0.0, -180.0), 40.0, Vector3(3.6, 1.0, 3.6))
	_place_weathered("res://assets/models/tevy/wrecked-bus.glb", Vector3(24.0, 0.0, -310.0), 96.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/concrete-block-barricade.glb", Vector3(-15.4, 0.0, -300.0), 88.0, Vector3(2.4, 1.2, 1.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(-360.0, 0.0, -560.0), 12.0, Vector3(26.0, 12.4, 46.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(-338.0, 0.0, -536.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-332.0, 0.0, -548.0), 15.0, Vector3(8.0, 3.0, 8.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(300.0, 0.0, 430.0), -10.0, Vector3(40.0, 24.0, 30.0))
	_place("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(276.0, 0.0, 408.0), 40.0, Vector3(3.3, 3.0, 7.5))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-390.0, 0.0, 40.0), 24.0, Vector3(22.0, 13.4, 18.0))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-372.0, 0.05, 62.0), 200.0, Vector3(4.6, 10.2, 5.2))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(420.0, 0.0, -120.0), -8.0, Vector3(36.0, 10.0, 26.0))
	_place("res://assets/models/tevy/container-stack-40-ft-two-high.glb", Vector3(444.0, 0.0, -96.0), 70.0, Vector3(5.4, 5.3, 12.3))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(-418.0, 0.0, -168.0), 12.0, Vector3(6.0, 2.0, 6.0))
	_place("res://assets/models/tevy/steel-drum.glb", Vector3(-414.0, 0.0, -188.0), 0.0, Vector3(0.7, 1.1, 0.7))
	_place("res://assets/models/tevy/steel-drum-red.glb", Vector3(-415.2, 0.0, -189.1), 16.0, Vector3(0.7, 1.1, 0.7))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(-400.0, 0.0, -198.0), 70.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(-452.0, 0.0, -164.0), 20.0, Vector3(1.4, 8.0, 1.4))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(372.0, 0.0, 268.0), 18.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(404.0, 0.0, 262.0), 40.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(408.0, 0.0, 296.0), 30.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(376.0, 0.0, 304.0), 50.0, Vector3(1.4, 8.0, 1.4))
	_place("res://assets/models/tevy/tyre-stack.glb", Vector3(-430.0, 0.0, 272.0), 10.0, Vector3(1.4, 1.6, 1.4))
	_place("res://assets/models/tevy/burn-barrel.glb", Vector3(-426.0, 0.0, 266.0), 0.0, Vector3(0.8, 1.2, 0.8))
	_place("res://assets/models/tevy/dead-thornbush.glb", Vector3(-418.0, 0.0, 258.0), 20.0, Vector3(1.6, 1.4, 1.6))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(-452.0, 0.0, 292.0), 40.0, Vector3(1.6, 7.0, 1.6))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-448.0, 0.0, 266.0), 92.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/scrap-wall-lookout.glb", Vector3(-447.4, 0.0, 274.0), 88.0, Vector3(4.6, 6.4, 4.2))
	_place("res://assets/models/tevy/shipping-container-20ft.glb", Vector3(-422.0, 0.0, 282.0), 18.0, Vector3(2.6, 2.7, 6.2))
	_place("res://assets/models/tevy/rain-water-collector.glb", Vector3(-418.0, 0.0, 274.0), 0.0, Vector3(2.9, 2.2, 2.9))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(248.0, 0.0, 28.0), 20.0, Vector3(6.0, 2.0, 6.0))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(236.0, 0.0, 22.0), 30.0, Vector3(1.4, 8.0, 1.4))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(292.0, 0.0, 68.0), 70.0, Vector3(1.4, 8.0, 1.4))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(242.0, 0.0, 64.0), 40.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/rubble-pile-set.glb", Vector3(286.0, 0.0, 24.0), 12.0, Vector3(12.0, 3.0, 8.0))
	_shoreline()

func _districts() -> void:
	_place_weathered("res://assets/models/tevy/cooling-tower.glb", Vector3(-620.0, 0.0, -80.0), 18.0, Vector3(28.0, 36.0, 28.0))
	_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(-598.0, 0.0, -62.0), 70.0, Vector3(10.0, 2.4, 2.2))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-642.0, 0.0, -58.0), 20.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(-646.0, 0.0, -104.0), 30.0, Vector3(1.4, 8.0, 1.4))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(-540.0, 0.0, 360.0), -12.0, Vector3(36.0, 10.0, 26.0))
	_place("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-568.0, 0.0, 392.0), 28.0, Vector3(22.0, 13.4, 18.0))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-512.0, 0.06, 348.0), 40.0, Vector3(5.6, 3.4, 6.8))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-508.0, 0.05, 378.0), 200.0, Vector3(4.6, 10.2, 5.2))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(-552.0, 0.0, 338.0), 16.0, Vector3(6.0, 2.0, 6.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(180.0, 0.0, 620.0), 8.0, Vector3(40.0, 24.0, 30.0))
	_place("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(156.0, 0.0, 598.0), 40.0, Vector3(3.3, 3.0, 7.5))
	_place("res://assets/models/tevy/abandoned-hospital-set.glb", Vector3(204.0, 0.0, 604.0), 12.0, Vector3(8.0, 2.0, 2.2))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(-80.0, 0.0, -980.0), 6.0, Vector3(26.0, 12.4, 46.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(-58.0, 0.0, -956.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(-48.0, 0.0, -1010.0), 88.0, Vector3(4.0, 4.6, 20.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-108.0, 0.0, -1004.0), 22.0, Vector3(8.0, 3.0, 8.0))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(470.0, 0.0, -420.0), -20.0, Vector3(32.0, 9.4, 24.0))
	_place("res://assets/models/tevy/container-stack-40-ft-two-high.glb", Vector3(494.0, 0.0, -398.0), 64.0, Vector3(5.4, 5.3, 12.3))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(448.0, 0.0, -446.0), 18.0, Vector3(3.4, 3.3, 12.2))
	_place_weathered("res://assets/models/tevy/gas-tanks.glb", Vector3(-640.0, 0.0, -420.0), -8.0, Vector3(28.0, 14.0, 18.0))
	_place("res://assets/models/tevy/rubble-pile-set.glb", Vector3(-612.0, 0.0, -442.0), 30.0, Vector3(12.0, 3.0, 8.0))
	_place("res://assets/models/tevy/cold-war-bunker-blast-door.glb", Vector3(-668.0, 0.4, -398.0), 20.0, Vector3(4.2, 4.0, 4.2))
	_place("res://assets/models/tevy/lattice-tv-tower.glb", Vector3(-590.0, 0.0, 120.0), 0.0, Vector3(8.0, 30.0, 8.0))
	_place("res://assets/models/tevy/radio-mast-camp.glb", Vector3(80.0, 0.0, 540.0), 14.0, Vector3(12.6, 16.8, 11.0))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(48.0, 0.0, 560.0), 12.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/scrap-wall-gate.glb", Vector3(58.0, 0.0, 562.0), 8.0, Vector3(6.0, 3.4, 1.4))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(70.0, 0.06, 548.0), 190.0, Vector3(5.6, 3.4, 6.8))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(-500.0, 0.0, 80.0), 40.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(510.0, 0.0, 90.0), 70.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/concrete-frame-build.glb", Vector3(-200.0, 0.0, 560.0), 22.0, Vector3(24.0, 18.0, 18.0))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(-178.0, 0.0, 542.0), 10.0, Vector3(6.0, 2.0, 6.0))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(-188.0, 0.0, 586.0), 40.0, Vector3(1.6, 7.0, 1.6))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(240.0, 0.0, -780.0), 18.0, Vector3(1.4, 8.0, 1.4))
	_place("res://assets/models/tevy/rock-outcrop.glb", Vector3(-700.0, 0.2, 40.0), 25.0, Vector3(6.0, 3.0, 5.0))
	_place("res://assets/models/tevy/fallen-log.glb", Vector3(300.0, 0.0, 520.0), 70.0, Vector3(6.0, 0.6, 0.8))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(560.0, 0.0, 220.0), -18.0, Vector3(26.0, 12.4, 46.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(582.0, 0.0, 246.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(534.0, 0.0, 198.0), 24.0, Vector3(8.0, 3.0, 8.0))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(-760.0, 0.0, 180.0), 16.0, Vector3(36.0, 10.0, 26.0))
	_place("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-788.0, 0.0, 214.0), 32.0, Vector3(22.0, 13.4, 18.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(240.0, 0.0, 980.0), -6.0, Vector3(40.0, 24.0, 30.0))
	_place("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(214.0, 0.0, 956.0), 48.0, Vector3(3.3, 3.0, 7.5))
	_place_weathered("res://assets/models/tevy/gas-tanks.glb", Vector3(-720.0, 0.0, -620.0), 12.0, Vector3(28.0, 14.0, 18.0))
	_place("res://assets/models/tevy/rubble-pile-set.glb", Vector3(-692.0, 0.0, -598.0), 20.0, Vector3(12.0, 3.0, 8.0))
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(620.0, 0.0, -280.0), 8.0, Vector3(24.0, 18.0, 18.0))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(598.0, 0.0, -258.0), 14.0, Vector3(6.0, 2.0, 6.0))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(40.0, 0.0, -1280.0), 86.0, Vector3(4.0, 4.6, 20.0))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(-180.0, 0.0, -1320.0), 10.0, Vector3(32.0, 9.4, 24.0))
	_place("res://assets/models/tevy/cooling-tower.glb", Vector3(640.0, 0.0, 640.0), 22.0, Vector3(28.0, 36.0, 28.0))
	_place("res://assets/models/tevy/armoured-scrap-truck.glb", Vector3(48.0, 0.0, -240.0), 16.0, Vector3(3.4, 3.2, 7.2))
	_place("res://assets/models/tevy/tracked-infantry-fighting-vehicle.glb", Vector3(-64.0, 0.0, -420.0), 70.0, Vector3(3.6, 2.8, 7.4))
	_place("res://assets/models/tevy/fuel-truck.glb", Vector3(72.0, 0.0, -60.0), 100.0, Vector3(3.2, 3.4, 9.0))
	_place("res://assets/models/tevy/tow-truck.glb", Vector3(-88.0, 0.0, 70.0), 40.0, Vector3(3.0, 3.0, 7.6))
	_place("res://assets/models/tevy/military-utility-vehicle.glb", Vector3(96.0, 0.0, 24.0), 28.0, Vector3(2.6, 2.4, 5.4))
	_place("res://assets/models/tevy/spooky-tree.glb", Vector3(-96.0, 0.0, 120.0), 12.0, Vector3(4.0, 9.0, 4.0))
	_place("res://assets/models/tevy/spooky-tree.glb", Vector3(110.0, 0.0, -200.0), 40.0, Vector3(4.2, 9.4, 4.2))
	_outer_ring()

func _outer_ring() -> void:
	_place_weathered("res://assets/models/tevy/workshop-building.glb", Vector3(-680.0, 0.0, 520.0), 14.0, Vector3(17.0, 8.0, 15.0))
	_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(-652.0, 0.0, 538.0), 80.0, Vector3(10.0, 2.4, 2.2))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(-704.0, 0.0, 498.0), 22.0, Vector3(6.0, 2.0, 6.0))
	_place("res://assets/models/tevy/water-tower.glb", Vector3(520.0, 0.1, 780.0), -16.0, Vector3(6.0, 18.0, 9.5))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(498.0, 0.0, 756.0), 18.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/cold-war-bunker-blast-door.glb", Vector3(-480.0, 0.4, -860.0), 30.0, Vector3(4.2, 4.0, 4.2))
	_place("res://assets/models/tevy/timber-sandbag-bunker.glb", Vector3(-462.0, 0.0, -842.0), 12.0, Vector3(8.0, 3.4, 7.0))
	_place("res://assets/models/tevy/earth-filled-barrier-block.glb", Vector3(-502.0, 0.0, -878.0), 40.0, Vector3(3.2, 1.6, 2.2))
	_place_weathered("res://assets/models/tevy/truck-stop-canopy.glb", Vector3(340.0, 0.0, -160.0), -8.0, Vector3(18.0, 7.0, 12.0))
	_place("res://assets/models/tevy/fuel-truck.glb", Vector3(356.0, 0.0, -178.0), 70.0, Vector3(3.2, 3.4, 9.0))
	_place("res://assets/models/tevy/steel-drum.glb", Vector3(328.0, 0.0, -148.0), 0.0, Vector3(0.8, 1.2, 0.8))
	_place("res://assets/models/tevy/timber-sandbag-bunker.glb", Vector3(-300.0, 0.0, 720.0), 24.0, Vector3(8.0, 3.4, 7.0))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-278.0, 0.05, 742.0), 200.0, Vector3(4.6, 10.2, 5.2))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(120.0, 0.0, -1100.0), 88.0, Vector3(4.0, 4.6, 20.0))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(126.0, 0.0, -1124.0), 86.0, Vector3(4.0, 4.6, 20.0))
	_place("res://assets/models/tevy/rubble-pile-set.glb", Vector3(96.0, 0.0, -1084.0), 16.0, Vector3(12.0, 3.0, 8.0))
	_place_weathered("res://assets/models/tevy/abandoned-warehouse.glb", Vector3(700.0, 0.0, -40.0), 12.0, Vector3(22.0, 9.6, 31.0))
	_place("res://assets/models/tevy/container-stack-40-ft-two-high.glb", Vector3(724.0, 0.0, -18.0), 70.0, Vector3(5.4, 5.3, 12.3))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(676.0, 0.0, -62.0), 24.0, Vector3(3.4, 3.3, 12.2))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(-540.0, 0.0, -980.0), -12.0, Vector3(26.0, 12.4, 46.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(-518.0, 0.0, -956.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place("res://assets/models/tevy/radio-mast-camp.glb", Vector3(-568.0, 0.0, -1004.0), 18.0, Vector3(12.6, 16.8, 11.0))
	for i in 18:
		var ang := float(i) * 0.72
		var x := cos(ang) * (420.0 + float(i % 5) * 36.0)
		var z := sin(ang) * (380.0 + float(i % 4) * 48.0) - 80.0
		if absf(x) < 40.0 and z > -1180.0 and z < 180.0:
			continue
		_place("res://assets/models/tevy/dead-spruce.glb", Vector3(x, 0.0, z), float(i) * 17.0, Vector3(1.5, 8.2, 1.5))
		_place("res://assets/models/tevy/tree-stump.glb", Vector3(x + 4.0, 0.0, z - 3.0), float(i) * 31.0, Vector3(1.2, 0.8, 1.2))
	_start_wreck_belt()

func _start_wreck_belt() -> void:
	var marks := [
		["res://assets/models/tevy/wrecked-bus.glb", -24.0, 16.0, 78.0, Vector3(3.4, 3.3, 12.2)],
		["res://assets/models/tevy/burnt-truck-cab.glb", 24.0, 12.0, 100.0, Vector3(4.2, 3.4, 6.2)],
		["res://assets/models/tevy/rock-outcrop.glb", -22.0, 28.0, 16.0, Vector3(3.4, 1.3, 3.2)],
		["res://assets/models/tevy/shipping-container-20ft.glb", 23.0, 26.0, 12.0, Vector3(2.6, 2.7, 6.2)],
		["res://assets/models/tevy/shipping-container-40ft.glb", -32.0, -46.0, 8.0, Vector3(2.6, 2.7, 12.3)],
		["res://assets/models/tevy/container-stack-40-ft-two-high.glb", 34.0, -72.0, 84.0, Vector3(5.4, 5.3, 12.3)],
		["res://assets/models/tevy/rock-outcrop.glb", -30.0, 8.0, 20.0, Vector3(3.6, 2.2, 3.4)],
		["res://assets/models/tevy/rubble-heap-medium.glb", 29.0, -28.0, 40.0, Vector3(6.0, 2.0, 6.0)],
		["res://assets/models/tevy/concrete-block-barricade.glb", -26.0, -90.0, 86.0, Vector3(4.0, 1.6, 2.2)],
		["res://assets/models/tevy/tyre-and-pallet-barricade.glb", 27.0, -110.0, 12.0, Vector3(4.2, 1.8, 2.4)],
		["res://assets/models/tevy/wrecked-pickup.glb", -34.0, -130.0, 40.0, Vector3(3.0, 2.2, 5.4)],
		["res://assets/models/tevy/steam-pipe-run.glb", 32.0, -150.0, 90.0, Vector3(10.0, 2.4, 2.2)],
		["res://assets/models/tevy/dead-spruce.glb", -36.0, -64.0, 20.0, Vector3(1.6, 9.0, 1.6)],
		["res://assets/models/tevy/dead-spruce.glb", 38.0, -40.0, 70.0, Vector3(1.5, 8.4, 1.5)],
		["res://assets/models/tevy/dead-spruce.glb", -38.0, -160.0, 10.0, Vector3(1.4, 8.0, 1.4)],
		["res://assets/models/tevy/dead-spruce.glb", 36.0, -190.0, 50.0, Vector3(1.5, 8.6, 1.5)],
		["res://assets/models/tevy/scrap-wall-straight.glb", -27.0, -200.0, 8.0, Vector3(8.0, 3.2, 1.2)],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", 28.0, -220.0, 12.0, Vector3(3.2, 1.6, 2.2)],
	]
	for mark in marks:
		_place(mark[0], Vector3(float(mark[1]), 0.0, float(mark[2])), float(mark[3]), mark[4])

func _plinth(pos: Vector3, size: Vector3, yaw: float) -> void:
	var slab := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	slab.mesh = mesh
	var ground: float = host._island_height(pos.x, pos.z)
	slab.position = Vector3(pos.x, ground + size.y * 0.35, pos.z)
	slab.rotation_degrees.y = yaw
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/textures/pbr/concrete_floor_worn_001/concrete_floor_worn_001_diff_1k.jpg")
	mat.normal_enabled = true
	mat.normal_texture = load("res://assets/textures/pbr/concrete_floor_worn_001/concrete_floor_worn_001_nor_gl_1k.jpg")
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.22, 0.22, 0.22)
	mat.albedo_color = Color(0.46, 0.42, 0.34)
	mat.roughness = 0.94
	slab.material_override = mat
	host.add_child(slab)

func _shoreline() -> void:
	var rocks := [
		Vector3(548.0, 0.0, -18.0), Vector3(552.0, 0.0, -36.0), Vector3(546.0, 0.0, -58.0),
		Vector3(538.0, 0.0, -78.0), Vector3(542.0, 0.0, 8.0), Vector3(534.0, 0.0, 24.0),
		Vector3(-548.0, 0.0, -20.0), Vector3(-552.0, 0.0, -48.0), Vector3(-540.0, 0.0, 16.0),
	]
	for i in rocks.size():
		var pos: Vector3 = rocks[i]
		var model := "res://assets/models/tevy/rock-outcrop.glb" if i % 2 == 0 else "res://assets/models/tevy/rock-outcrop.glb"
		_place(model, pos, float(i * 17), Vector3(4.0, 2.0, 3.4))
		_place("res://assets/models/tevy/dead-spruce.glb", pos + Vector3(-8.0, 0.0, 4.0), float(i * 23), Vector3(1.4, 8.0, 1.4))
		_place("res://assets/models/tevy/dead-branches.glb", pos + Vector3(-5.0, 0.0, -3.0), float(i * 11), Vector3(2.2, 1.2, 2.2))

func _wrecks() -> void:
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(-22.5, 0.0, 2.2), 18.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/wrecked-pickup.glb", Vector3(40.0, 0.0, 16.0), 118.0, Vector3(2.4, 1.9, 5.8))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(-24.0, 0.0, -46.0), 40.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(34.0, 0.0, -88.0), 8.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(58.0, 0.0, -132.0), 70.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/wrecked-pickup.glb", Vector3(-52.0, 0.0, -120.0), 200.0, Vector3(2.4, 1.9, 5.8))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-36.0, 0.0, -210.0), 188.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(42.0, 0.0, -260.0), 24.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/wrecked-pickup.glb", Vector3(68.0, 0.0, 22.0), 140.0, Vector3(2.4, 1.9, 5.8))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(-58.0, 0.0, -88.0), 70.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(-34.0, 0.0, 14.0), 200.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/wrecked-pickup.glb", Vector3(516.0, 0.0, -48.0), 110.0, Vector3(2.4, 1.9, 5.8))
	_place_weathered("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(-48.0, 0.0, 28.0), 28.0, Vector3(3.3, 3.0, 7.5))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(44.0, 0.0, -8.0), 188.0, Vector3(4.2, 3.4, 6.2))
	_place_weathered("res://assets/models/tevy/tow-truck.glb", Vector3(-36.0, 0.0, -16.0), 74.0, Vector3(3.0, 2.9, 9.0))
	_place_weathered("res://assets/models/tevy/wrecked-pickup.glb", Vector3(64.0, 0.0, -36.0), 160.0, Vector3(2.8, 2.0, 5.5))
	_place("res://assets/models/tevy/armoured-scrap-truck.glb", Vector3(-64.0, 0.0, -48.0), 12.0, Vector3(2.5, 2.6, 6.8))
	_place_weathered("res://assets/models/tevy/tracked-infantry-fighting-vehicle.glb", Vector3(58.0, 0.0, 62.0), 200.0, Vector3(3.9, 4.0, 7.8))
	_place_weathered("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(108.0, 0.0, 74.0), 40.0, Vector3(3.3, 3.0, 7.5))
	_place_weathered("res://assets/models/tevy/fuel-truck.glb", Vector3(-188.0, 0.0, -58.0), 100.0, Vector3(3.3, 3.9, 9.2))
	_place_weathered("res://assets/models/tevy/tow-truck.glb", Vector3(176.0, 0.0, -196.0), 16.0, Vector3(3.0, 2.9, 9.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(118.0, 0.0, -168.0), 16.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(210.0, 0.0, -36.0), 92.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/concrete-utility-pole.glb", Vector3(280.0, 0.0, -34.0), 0.0, Vector3(0.6, 8.0, 0.6))
	_place("res://assets/models/tevy/concrete-utility-pole.glb", Vector3(360.0, 0.0, -38.0), 0.0, Vector3(0.6, 8.0, 0.6))
	_place("res://assets/models/tevy/concrete-utility-pole.glb", Vector3(440.0, 0.0, -36.0), 0.0, Vector3(0.6, 8.0, 0.6))
	_place("res://assets/models/tevy/steel-drum.glb", Vector3(300.0, 0.0, -42.0), 0.0, Vector3(0.7, 1.1, 0.7))
	_place("res://assets/models/tevy/burn-barrel.glb", Vector3(390.0, 0.0, -44.0), 0.0, Vector3(0.8, 1.2, 0.8))
	_place("res://assets/models/tevy/rubble-heap-small.glb", Vector3(470.0, 0.0, -46.0), 20.0, Vector3(3.6, 1.0, 3.6))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(-118.0, 0.0, 46.0), 40.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(96.0, 0.0, 64.0), 80.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/airfield/fuel_bowser.glb", Vector3(-132.0, 0.0, -48.0), 12.0, Vector3(2.4, 2.4, 5.8), true)
	_place("res://assets/props/ph/covered_car/covered_car_1k.gltf", Vector3(48.0, 0.0, 36.0), 1.0, Vector3(2.4, 1.8, 4.8))

func _props() -> void:
	var items := [
		["res://assets/props/ph/portable_generator/portable_generator_1k.gltf", Vector3(-8.6, 0.0, 44.6), 1.15, 20.0],
		["res://assets/props/ph/old_military_compressor/old_military_compressor_1k.gltf", Vector3(-9.4, 0.0, 46.8), 1.0, 35.0],
		["res://assets/props/ph/portable_welding_cart/portable_welding_cart_1k.gltf", Vector3(-5.4, 0.0, 44.2), 1.0, 12.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(13.2, 0.0, 20.0), 1.0, 8.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(14.8, 0.0, 19.1), 1.0, -4.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(-13.6, 0.0, -70.0), 1.0, 92.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(-13.4, 0.0, -72.4), 1.0, 86.0],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", Vector3(-14.6, 0.0, -6.0), 1.0, 88.0],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", Vector3(-14.4, 0.0, -7.2), 1.0, 92.0],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", Vector3(14.8, 0.0, -190.0), 1.0, 4.0],
		["res://assets/models/tevy/tyre-barrier.glb", Vector3(13.8, 0.0, -24.0), 1.0, 6.0],
		["res://assets/models/tevy/tyre-barrier.glb", Vector3(-14.2, 0.0, -160.0), 1.0, 178.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", Vector3(9.6, 0.0, 16.4), 1.0, 0.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", Vector3(10.2, 0.12, 16.6), 1.0, 24.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", Vector3(-16.4, 0.0, -96.0), 1.0, 40.0],
		["res://assets/props/ph/rusted_wheel_rim_01/rusted_wheel_rim_01_1k.gltf", Vector3(11.1, 0.0, 15.3), 1.0, 30.0],
		["res://assets/props/ph/metal_jerrycan/metal_jerrycan_1k.gltf", Vector3(-18.4, 0.0, 3.6), 1.0, 15.0],
		["res://assets/props/ph/metal_jerrycan/metal_jerrycan_1k.gltf", Vector3(-18.9, 0.0, 4.1), 1.0, 48.0],
		["res://assets/props/ph/can_rusted/can_rusted_1k.gltf", Vector3(-17.6, 0.0, 3.1), 1.0, 10.0],
		["res://assets/props/ph/barrel_03/barrel_03_1k.gltf", Vector3(-22.6, 0.0, 7.4), 1.0, 0.0],
		["res://assets/props/ph/barrel_03/barrel_03_1k.gltf", Vector3(-23.3, 0.0, 8.0), 1.0, 25.0],
		["res://assets/props/ph/Barrel_02/Barrel_02_1k.gltf", Vector3(26.8, 0.0, 41.2), 1.0, 18.0],
		["res://assets/models/tevy/burn-barrel.glb", Vector3(16.4, 0.0, 44.0), 1.0, 0.0],
		["res://assets/models/tevy/burn-barrel.glb", Vector3(-60.0, 0.0, -22.0), 1.0, 20.0],
		["res://assets/models/tevy/dumpster.glb", Vector3(12.8, 0.0, 54.5), 1.0, 100.0],
		["res://assets/models/tevy/dumpster.glb", Vector3(-54.0, 0.0, 8.0), 1.0, 70.0],
		["res://assets/props/ph/old_military_crate/old_military_crate_1k.gltf", Vector3(7.4, 0.0, 55.2), 1.0, 12.0],
		["res://assets/props/ph/wooden_military_crate/wooden_military_crate_1k.gltf", Vector3(-6.4, 0.0, 58.8), 1.0, 30.0],
		["res://assets/props/ph/wooden_ladder/wooden_ladder_1k.gltf", Vector3(33.2, 0.0, 55.4), 1.0, 200.0],
		["res://assets/props/ph/propane_tank/propane_tank_1k.gltf", Vector3(-16.2, 0.0, 53.4), 1.0, 0.0],
		["res://assets/props/ph/power_box_01/power_box_01_1k.gltf", Vector3(-14.6, 0.0, 50.2), 1.0, 90.0],
		["res://assets/props/ph/utility_box_01/utility_box_01_1k.gltf", Vector3(32.4, 0.0, 55.6), 1.0, 200.0],
		["res://assets/props/ph/metal_trash_can/metal_trash_can_1k.gltf", Vector3(31.0, 0.0, 54.2), 1.0, 0.0],
		["res://assets/props/ph/metal_toolbox/metal_toolbox_1k.gltf", Vector3(-5.6, 0.0, 57.4), 1.0, 25.0],
		["res://assets/props/ph/industrial_storage_cart/industrial_storage_cart_1k.gltf", Vector3(6.4, 0.0, 49.6), 1.0, 70.0],
		["res://assets/props/ph/modular_industrial_pipes_01/modular_industrial_pipes_01_1k.gltf", Vector3(-12.2, 0.0, 43.5), 1.0, 90.0],
		["res://assets/props/ph/modular_industrial_pipes_01/modular_industrial_pipes_01_1k.gltf", Vector3(-70.0, 0.0, -34.0), 1.0, 20.0],
		["res://assets/props/crate/wooden_crate_01_1k.gltf", Vector3(38.2, 0.0, 56.8), 1.2, 16.0],
		["res://assets/props/barrel/Barrel_01_1k.gltf", Vector3(26.0, 0.0, 42.5), 1.0, 0.0],
		["res://assets/props/ph/wooden_military_crate/wooden_military_crate_1k.gltf", Vector3(518.4, 0.0, -36.2), 1.0, 8.0],
		["res://assets/props/ph/barrel_03/barrel_03_1k.gltf", Vector3(516.2, 0.0, -34.4), 1.0, 12.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", Vector3(512.0, 0.0, -30.0), 1.0, 20.0],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", Vector3(508.0, 0.0, -24.0), 1.0, 80.0],
		["res://assets/models/tevy/tyre-barrier.glb", Vector3(510.5, 0.0, -44.0), 1.0, 10.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(-38.0, 0.0, -4.0), 1.0, 12.0],
		["res://assets/props/ph/barrel_03/barrel_03_1k.gltf", Vector3(-52.0, 0.0, 8.0), 1.0, 0.0],
		["res://assets/props/ph/old_military_crate/old_military_crate_1k.gltf", Vector3(-40.0, 0.0, 8.4), 1.0, 18.0],
		["res://assets/models/tevy/dumpster.glb", Vector3(70.0, 0.0, -136.0), 1.0, 20.0],
		["res://assets/props/ph/Barrel_02/Barrel_02_1k.gltf", Vector3(86.0, 0.0, -140.0), 1.0, 8.0],
		["res://assets/models/tevy/burn-barrel.glb", Vector3(68.0, 0.0, -158.0), 1.0, 0.0],
		["res://assets/props/ph/modular_industrial_pipes_01/modular_industrial_pipes_01_1k.gltf", Vector3(-160.0, 0.0, 96.0), 1.0, 30.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(42.0, 0.0, 66.0), 1.0, 70.0],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", Vector3(50.0, 0.0, 68.0), 1.0, 12.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", Vector3(-18.0, 0.0, -8.0), 1.0, 40.0],
		["res://assets/models/tevy/burn-barrel.glb", Vector3(-26.0, 0.0, -10.0), 1.0, 0.0],
		["res://assets/props/ph/barrel_03/barrel_03_1k.gltf", Vector3(-158.0, 0.0, 98.0), 1.0, 10.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", Vector3(-154.0, 0.0, 100.0), 1.0, 20.0],
		["res://assets/models/tevy/dumpster.glb", Vector3(-176.0, 0.0, 98.0), 1.0, 40.0],
		["res://assets/props/ph/old_military_crate/old_military_crate_1k.gltf", Vector3(148.0, 0.0, 108.0), 1.0, 12.0],
		["res://assets/models/tevy/burn-barrel.glb", Vector3(146.0, 0.0, 110.0), 1.0, 0.0],
		["res://assets/props/ph/Barrel_02/Barrel_02_1k.gltf", Vector3(524.2, 0.0, -37.4), 1.0, 16.0],
		["res://assets/props/ph/can_rusted/can_rusted_1k.gltf", Vector3(523.4, 0.0, -41.6), 1.0, 8.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(498.0, 0.0, -58.0), 1.15, 20.0],
		["res://assets/models/tevy/dead-branches.glb", Vector3(514.0, 0.0, -48.0), 1.3, 40.0],
		["res://assets/models/tevy/corrugated-sheet-barricade-fence.glb", Vector3(520.0, 0.0, -36.0), 1.0, 70.0],
		["res://assets/models/tevy/steel-drum-red.glb", Vector3(523.2, 0.0, -38.6), 1.0, 12.0],
		["res://assets/models/tevy/tyre-stack.glb", Vector3(521.8, 0.0, -42.4), 1.0, 20.0],
		["res://assets/models/tevy/rubble-heap-small.glb", Vector3(512.0, 0.0, -52.0), 1.0, 20.0],
		["res://assets/models/tevy/fallen-log.glb", Vector3(506.0, 0.0, -46.0), 1.0, 70.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(124.0, 0.0, -18.0), 1.4, 20.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(-138.0, 0.0, 24.0), 1.6, 70.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(86.0, 0.0, -300.0), 1.8, 40.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", Vector3(-110.0, 0.0, -250.0), 2.0, 15.0],
	]
	for item in items:
		var pos: Vector3 = item[1]
		pos.y = host._island_height(pos.x, pos.z) + float(item[1].y)
		var scale := Vector3.ONE * float(item[2])
		host._instance_model(item[0], pos, scale, float(item[3]))

func _start_clutter() -> void:
	var items := [
		["res://assets/models/tevy/concrete-block-barricade.glb", Vector3(-15.2, 0.0, 12.0), 1.0, 88.0],
		["res://assets/models/tevy/concrete-block-barricade.glb", Vector3(-15.4, 0.0, 10.6), 1.0, 92.0],
		["res://assets/models/tevy/concrete-block-barricade.glb", Vector3(15.6, 0.0, -8.0), 1.0, 86.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-17.4, 0.1, -28.0), 1.0, 90.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-17.2, 0.1, -31.6), 1.0, 88.0],
		["res://assets/models/tevy/scrap-wall-lookout.glb", Vector3(18.4, 0.1, -42.0), 1.0, 90.0],
		["res://assets/models/tevy/scrap-metal-barricade-gate.glb", Vector3(-16.8, 0.0, 34.0), 1.0, 90.0],
		["res://assets/models/tevy/car-door-shield-barricade.glb", Vector3(16.6, 0.0, 14.0), 1.0, 8.0],
		["res://assets/models/tevy/tyre-and-pallet-barricade.glb", Vector3(-16.2, 0.0, -64.0), 1.0, 92.0],
		["res://assets/models/tevy/scrap-wall-gate.glb", Vector3(-15.8, 0.0, -52.0), 1.0, 88.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(16.8, 0.0, -56.0), 1.0, 94.0],
		["res://assets/models/tevy/car-door-shield-barricade.glb", Vector3(-16.4, 0.0, -48.0), 1.0, 80.0],
		["res://assets/models/tevy/pine-supply-crate-broken.glb", Vector3(34.0, 0.0, -82.0), 1.3, 20.0],
		["res://assets/models/tevy/tyre-stack.glb", Vector3(36.2, 0.0, -84.0), 1.0, 8.0],
		["res://assets/models/tevy/steel-drum.glb", Vector3(32.4, 0.0, -90.0), 1.0, 12.0],
		["res://assets/models/tevy/camouflage-net-on-poles.glb", Vector3(42.0, 0.0, 70.0), 1.0, 20.0],
		["res://assets/models/tevy/timber-sandbag-bunker.glb", Vector3(50.0, 0.0, 80.0), 1.0, 200.0],
		["res://assets/props/ph/rollershutter_door/rollershutter_door_1k.gltf", Vector3(-64.0, 0.0, 42.0), 1.0, 18.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-18.5, 0.0, 38.0), 1.1, 10.0],
		["res://assets/models/tevy/dead-branches.glb", Vector3(19.2, 0.0, 44.0), 1.3, 40.0],
		["res://assets/props/ph/rock_09/rock_09_1k.gltf", Vector3(16.2, 0.0, 22.0), 1.4, 10.0],
		["res://assets/models/tevy/rubble-heap-small.glb", Vector3(17.0, 0.0, 23.4), 1.6, 40.0],
		["res://assets/models/tevy/steel-drum.glb", Vector3(-18.6, 0.0, 6.2), 1.0, 0.0],
		["res://assets/models/tevy/steel-drum-red.glb", Vector3(-19.2, 0.0, 6.8), 1.0, 18.0],
		["res://assets/models/tevy/steel-drum.glb", Vector3(19.4, 0.0, -2.4), 1.0, 8.0],
		["res://assets/models/tevy/pine-supply-crate-broken.glb", Vector3(-17.8, 0.0, 4.4), 1.4, 16.0],
		["res://assets/models/tevy/pine-supply-crate-broken.glb", Vector3(18.2, 0.0, 18.6), 1.3, 40.0],
		["res://assets/models/tevy/steam-pipe-run.glb", Vector3(-24.0, -0.35, -4.0), 1.0, 90.0],
		["res://assets/models/tevy/guardrail-section.glb", Vector3(13.8, 0.15, 36.0), 1.0, 4.0],
		["res://assets/models/tevy/guardrail-section.glb", Vector3(-13.6, 0.15, -18.0), 1.0, 176.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", Vector3(-26.0, 0.05, 8.0), 1.0, 12.0],
		["res://assets/models/tevy/transformer-utility-pole.glb", Vector3(28.0, 0.3, -28.0), 1.0, 8.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", Vector3(-30.0, 0.05, -70.0), 1.0, 20.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", Vector3(32.0, 0.05, -120.0), 1.0, 4.0],
		["res://assets/models/tevy/corrugated-sheet-barricade-fence.glb", Vector3(-20.0, 0.25, 46.0), 1.0, 8.0],
		["res://assets/models/tevy/corrugated-sheet-barricade-fence.glb", Vector3(-24.0, 0.25, 46.4), 1.0, 6.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(-36.0, 0.0, 30.0), 1.6, 20.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(42.0, 0.7, -40.0), 0.7, 30.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(18.8, 0.0, 14.0), 0.55, 12.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-19.0, 0.0, 26.0), 1.0, 20.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(20.5, 0.0, 32.0), 1.0, 50.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-21.0, 0.0, 14.0), 1.15, 10.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(22.0, 0.0, -14.0), 1.05, 40.0],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-27.0, 0.0, -8.0), 0.95, 70.0],
		["res://assets/models/tevy/tree-stump.glb", Vector3(17.6, 0.1, 4.0), 1.2, 20.0],
		["res://assets/models/tevy/dead-branches.glb", Vector3(-18.4, 0.0, -12.0), 1.4, 30.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(70.0, 0.1, -140.0), 1.0, 12.0],
		["res://assets/models/tevy/steel-drum-red.glb", Vector3(-50.0, 0.0, 4.0), 1.0, 0.0],
		["res://assets/models/tevy/steel-drum.glb", Vector3(-50.6, 0.0, 4.7), 1.0, 16.0],
		["res://assets/models/tevy/concrete-block-barricade.glb", Vector3(110.0, 0.0, 78.0), 1.0, 20.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(-150.0, 0.7, 40.0), 0.85, 50.0],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(90.0, 0.0, 40.0), 2.6, 10.0],
	]
	for item in items:
		var pos: Vector3 = item[1]
		var lift := pos.y
		pos.y = host._island_height(pos.x, pos.z) + lift
		host._instance_model(item[0], pos, Vector3.ONE * float(item[2]), float(item[3]))

func _fences() -> void:
	_fence_line(Vector3(-62.0, 0.0, 58.0), Vector3(-62.0, 0.0, 78.0), 90.0, FENCE, 3.4)
	_fence_line(Vector3(-48.0, 0.0, 78.0), Vector3(-22.0, 0.0, 78.0), 0.0, SHEET_FENCE, 4.0)
	_fence_line(Vector3(52.0, 0.0, 70.0), Vector3(52.0, 0.0, 78.0), 90.0, FENCE, 3.4)
	_fence_line(Vector3(-110.0, 0.0, -150.0), Vector3(-28.0, 0.0, -150.0), 0.0, MESH_FENCE, 4.0)
	_fence_line(Vector3(-200.0, 0.0, -40.0), Vector3(-200.0, 0.0, 20.0), 90.0, SHEET_FENCE, 4.0)
	_fence_line(Vector3(210.0, 0.0, 20.0), Vector3(290.0, 0.0, 20.0), 0.0, SHEET_FENCE, 4.0)
	_fence_line(Vector3(-320.0, 0.0, -400.0), Vector3(-250.0, 0.0, -400.0), 0.0, FENCE, 3.4)

func _fence_line(from: Vector3, to: Vector3, yaw: float, path: String, step: float) -> void:
	var delta := to - from
	var length := delta.length()
	var steps := int(length / step)
	var dir := delta.normalized()
	for i in steps:
		if i % 5 == 3 or i % 7 == 5:
			continue
		var pos := from + dir * (float(i) * step)
		pos.y = host._island_height(pos.x, pos.z)
		var lean := 0.0
		if i % 4 == 1:
			lean = 7.0 if i % 2 == 0 else -6.0
		var scale := Vector3.ONE
		if path == MESH_FENCE or path == SHEET_FENCE:
			scale = Vector3.ONE
		elif path == FENCE:
			scale = Vector3.ONE
		var panel: Node3D = host._instance_model(path, pos, scale, yaw)
		if panel:
			host.seat_model(panel, 1.2)
			if lean != 0.0:
				panel.rotation_degrees.z = lean
		var span := step * 0.92
		host._collision_box("Fence", pos + Vector3(0, 1.15, 0), Vector3(0.25, 2.3, span) if absf(yaw) > 45.0 else Vector3(span, 2.3, 0.25))

func _cliffs() -> void:
	var spots := [
		[Vector3(860.0, 0.0, -40.0), 90.0, 0.78],
		[Vector3(280.0, 0.0, -220.0), 70.0, 0.52],
		[Vector3(-540.0, 0.0, -40.0), -90.0, 0.8],
		[Vector3(-260.0, 0.0, -380.0), -40.0, 0.54],
		[Vector3(40.0, 0.0, -1040.0), 8.0, 0.64],
		[Vector3(-30.0, 0.0, 760.0), 188.0, 0.6],
		[Vector3(360.0, 0.0, 460.0), 120.0, 0.54],
		[Vector3(-300.0, 0.0, 480.0), -140.0, 0.6],
		[Vector3(460.0, 0.0, -700.0), 40.0, 0.54],
		[Vector3(-470.0, 0.0, -700.0), -30.0, 0.56],
		[Vector3(520.0, 0.0, 180.0), 80.0, 0.5],
		[Vector3(-500.0, 0.0, 160.0), -70.0, 0.52],
	]
	for spot in spots:
		var pos: Vector3 = spot[0]
		pos.y = host._island_height(pos.x, pos.z) - 6.0
		host._instance_model("res://assets/models/tevy/cliff-face.glb", pos, Vector3.ONE * float(spot[2]), float(spot[1]))

func _break_pole(node: Node3D, path: String, pos: Vector3) -> void:
	if node == null or not ("utility-pole" in path):
		return
	var lean := 14.0 + fmod(absf(pos.x) + absf(pos.z), 17.0)
	node.rotation_degrees.x = lean if int(pos.z) % 2 == 0 else -lean * 0.7
	node.rotation_degrees.z = 9.0 if int(pos.x) % 2 == 0 else -11.0
	if int(absf(pos.z)) % 5 == 0:
		node.rotation_degrees.x = 72.0
		node.position.y -= 0.4

func _drop(path: String, x: float, z: float, scale: float, yaw: float) -> void:
	var y: float = host._island_height(x, z)
	if y < 62.0:
		return
	var sink := 0.0
	if "rubble" in path or "wreck" in path or "truck" in path or "log" in path:
		sink = 0.18
	var node: Node3D = host._instance_model(path, Vector3(x, y - sink, z), Vector3.ONE * scale, yaw)
	if node and not ("spruce" in path or "grass" in path or "branch" in path or "stump" in path or "rock" in path or "log" in path):
		_weather(node)

func _basin_watch() -> void:
	var posts := [
		Vector3(508.0, 0.0, -22.0), Vector3(506.0, 0.0, -40.0), Vector3(510.0, 0.0, -58.0),
		Vector3(548.0, 0.0, -18.0), Vector3(552.0, 0.0, -40.0), Vector3(546.0, 0.0, -62.0),
	]
	for i in posts.size():
		var pos: Vector3 = posts[i]
		pos.y = host._island_height(pos.x, pos.z)
		_radiation_sign(pos, 90.0 if pos.x < 528.0 else -90.0)
		_place("res://assets/models/tevy/temporary-mesh-fence-panel.glb", Vector3(pos.x, 0.0, pos.z + 4.2), 8.0, Vector3.ONE)
		if i % 2 == 0:
			_place("res://assets/models/tevy/dead-spruce.glb", Vector3(pos.x + (-3.0 if pos.x < 528.0 else 3.0), 0.0, pos.z - 2.0), float(i * 27), Vector3(1.3, 7.4, 1.3))
	_place("res://assets/models/tevy/steel-drum.glb", Vector3(518.0, 0.0, -28.0), 12.0, Vector3(0.7, 1.1, 0.7))
	_place("res://assets/models/tevy/rubble-heap-small.glb", Vector3(516.0, 0.0, -52.0), 30.0, Vector3(2.4, 0.8, 2.4))
	_place("res://assets/models/tevy/wooden-pallet-grey.glb", Vector3(528.0, 0.85, -40.0), 16.0, Vector3(1.8, 0.25, 1.6))
	_place("res://assets/models/tevy/rubble-heap-medium.glb", Vector3(525.2, 0.0, -41.4), 18.0, Vector3(3.4, 1.3, 3.2))

func _radiation_sign(pos: Vector3, yaw: float) -> void:
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.035
	post_mesh.bottom_radius = 0.04
	post_mesh.height = 2.6
	post.mesh = post_mesh
	post.position = pos + Vector3(0.0, 1.3, 0.0)
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = Color(0.22, 0.2, 0.16)
	post_mat.metallic = 0.35
	post_mat.roughness = 0.62
	post.material_override = post_mat
	host.add_child(post)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.35, 1.35, 0.05)
	board.mesh = board_mesh
	board.position = pos + Vector3(0.0, 2.35, 0.0)
	board.rotation_degrees.y = yaw
	var board_mat := StandardMaterial3D.new()
	board_mat.albedo_texture = host._file_texture("res://assets/textures/radiation_sign.png")
	board_mat.roughness = 0.78
	board_mat.metallic = 0.05
	board.material_override = board_mat
	host.add_child(board)

func _sight_fill() -> void:
	var clusters := [
		[Vector3(62.0, 0.0, -132.0), "res://assets/models/tevy/scrap-shanty.glb", Vector3(5.6, 3.4, 6.8)],
		[Vector3(96.0, 0.0, -168.0), "res://assets/models/tevy/workshop-building.glb", Vector3(17.0, 8.0, 15.0)],
		[Vector3(108.0, 0.0, -128.0), "res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(22.0, 13.4, 18.0)],
		[Vector3(-404.0, 0.0, -214.0), "res://assets/models/tevy/warehouse.glb", Vector3(32.0, 9.4, 24.0)],
		[Vector3(-468.0, 0.0, -156.0), "res://assets/models/tevy/scrap-shanty.glb", Vector3(5.6, 3.4, 6.8)],
		[Vector3(-392.0, 0.0, -148.0), "res://assets/models/tevy/watchtower-scrap.glb", Vector3(4.6, 10.2, 5.2)],
		[Vector3(248.0, 0.0, 72.0), "res://assets/models/tevy/abandoned-warehouse.glb", Vector3(22.0, 9.6, 31.0)],
		[Vector3(292.0, 0.0, 18.0), "res://assets/models/tevy/scrap-shanty.glb", Vector3(5.6, 3.4, 6.8)],
		[Vector3(412.0, 0.0, 246.0), "res://assets/models/tevy/workshop-building.glb", Vector3(17.0, 8.0, 15.0)],
		[Vector3(368.0, 0.0, 312.0), "res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(22.0, 13.4, 18.0)],
		[Vector3(-318.0, 0.0, -468.0), "res://assets/models/tevy/factory-hall.glb", Vector3(26.0, 12.4, 46.0)],
		[Vector3(-248.0, 0.0, -404.0), "res://assets/models/tevy/scrap-shanty.glb", Vector3(5.6, 3.4, 6.8)],
		[Vector3(640.0, 0.0, -420.0), "res://assets/models/tevy/warehouse.glb", Vector3(32.0, 9.4, 24.0)],
		[Vector3(-620.0, 0.0, 280.0), "res://assets/models/tevy/hospital-building.glb", Vector3(40.0, 24.0, 30.0)],
		[Vector3(180.0, 0.0, 860.0), "res://assets/models/tevy/factory-hall.glb", Vector3(26.0, 12.4, 46.0)],
		[Vector3(-420.0, 0.0, 640.0), "res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(22.0, 13.4, 18.0)],
	]
	for i in clusters.size():
		var item: Array = clusters[i]
		var pos: Vector3 = item[0]
		if _blocked(pos.x, pos.z) and i < 12:
			pos += Vector3(18.0, 0.0, -14.0)
		_place_weathered(item[1], pos, float(i * 17 - 20), item[2])
		_place("res://assets/models/tevy/rubble-heap-medium.glb", pos + Vector3(14.0, 0.0, 8.0), float(i * 23), Vector3(6.0, 2.0, 6.0))
		_place("res://assets/models/tevy/wrecked-sedan.glb", pos + Vector3(-12.0, 0.0, 10.0), float(i * 31), Vector3(3.1, 1.8, 4.8))
		_place("res://assets/models/tevy/steam-pipe-run.glb", pos + Vector3(8.0, 0.0, -12.0), float(i * 19), Vector3(10.0, 2.4, 2.2))
		for n in 6:
			var ang := float(n) * 1.05 + float(i)
			_drop("res://assets/models/tevy/dead-spruce.glb", pos.x + cos(ang) * 22.0, pos.z + sin(ang) * 18.0, 1.15, float(n * 40 + i * 9))
			_drop("res://assets/models/tevy/dead-thornbush.glb", pos.x + cos(ang) * 14.0, pos.z + sin(ang) * 12.0, 1.1, float(n * 17))

func _fuel_road() -> void:
	var marks := [
		["res://assets/models/tevy/concrete-utility-pole.glb", 72.0, -28.0, 1.0, 8.0],
		["res://assets/models/tevy/wrecked-sedan.glb", 96.0, -46.0, 1.0, 78.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", 118.0, -22.0, 1.0, 20.0],
		["res://assets/models/tevy/transformer-utility-pole.glb", 148.0, -30.0, 1.0, 4.0],
		["res://assets/models/tevy/burnt-truck-cab.glb", 176.0, -48.0, 1.0, 100.0],
		["res://assets/models/tevy/steel-drum-red.glb", 188.0, -24.0, 1.0, 12.0],
		["res://assets/models/tevy/concrete-block-barricade.glb", 214.0, -50.0, 1.0, 86.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", 236.0, -27.0, 1.0, 10.0],
		["res://assets/models/tevy/wrecked-bus.glb", 268.0, -52.0, 1.0, 92.0],
		["res://assets/models/tevy/rubble-heap-large.glb", 292.0, -20.0, 1.0, 40.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", 318.0, -48.0, 1.0, 8.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", 344.0, -29.0, 1.0, 6.0],
		["res://assets/models/tevy/wrecked-pickup.glb", 372.0, -50.0, 1.0, 70.0],
		["res://assets/models/tevy/burn-barrel.glb", 396.0, -22.0, 1.0, 0.0],
		["res://assets/models/tevy/earth-filled-barrier-block.glb", 422.0, -49.0, 1.0, 12.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", 448.0, -28.0, 1.0, 14.0],
		["res://assets/models/tevy/wrecked-sedan.glb", 470.0, -52.0, 1.0, 40.0],
		["res://assets/models/tevy/tyre-barrier.glb", 492.0, -24.0, 1.0, 80.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", 508.0, -54.0, 1.0, 18.0],
		["res://assets/props/ph/concrete_road_barrier_02/concrete_road_barrier_02_1k.gltf", 84.0, -18.0, 1.0, 8.0],
		["res://assets/props/ph/modular_pipes/modular_pipes_1k.gltf", 132.0, -18.0, 1.0, 20.0],
		["res://assets/props/ph/cement_bag/cement_bag_1k.gltf", 204.0, -19.0, 1.0, 30.0],
		["res://assets/props/ph/steel_frame_shelves_01/steel_frame_shelves_01_1k.gltf", 330.0, -18.0, 1.0, 12.0],
		["res://assets/models/tevy/rock-outcrop.glb", 410.0, -16.0, 1.8, 40.0],
		["res://assets/models/tevy/rock-outcrop.glb", 486.0, -68.0, 0.7, 70.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", 536.0, -18.0, 1.0, 20.0],
	]
	for mark in marks:
		_drop(mark[0], float(mark[1]), float(mark[2]), float(mark[3]), float(mark[4]))
	for i in 28:
		var x := 64.0 + float(i) * 16.0
		_drop("res://assets/models/tevy/dead-spruce.glb", x, -62.0 - float(i % 3) * 3.0, 0.9 + float(i % 4) * 0.12, float(i * 17))
		_drop("res://assets/models/tevy/dead-branches.glb", x + 4.0, -18.0, 1.3, float(i * 23))
		_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x - 3.0, -58.0, 1.6, float(i * 11))
		if i % 2 == 0:
			_drop("res://assets/models/tevy/dead-branches.glb", x, -44.0, 1.05, float(i * 9))
			_drop("res://assets/props/ph/bark_debris_01/bark_debris_01_1k.gltf", x + 2.0, -41.0, 1.4, float(i * 13))

func _ruin_belts() -> void:
	var extra := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", 86.0, 36.0, 18.0, Vector3(22.0, 13.4, 18.0)],
		["res://assets/models/tevy/workshop-building.glb", -118.0, -36.0, 70.0, Vector3(17.0, 8.0, 15.0)],
		["res://assets/models/tevy/scrap-shanty.glb", 64.0, -78.0, 20.0, Vector3(5.6, 3.4, 6.8)],
		["res://assets/models/tevy/scrap-shanty.glb", -78.0, -92.0, 200.0, Vector3(5.6, 3.4, 6.8)],
		["res://assets/models/tevy/abandoned-warehouse.glb", 132.0, 48.0, -12.0, Vector3(22.0, 9.6, 31.0)],
		["res://assets/models/tevy/concrete-frame-build.glb", -128.0, 148.0, 16.0, Vector3(24.0, 18.0, 18.0)],
		["res://assets/models/tevy/hospital-building.glb", 210.0, 168.0, -8.0, Vector3(40.0, 24.0, 30.0)],
		["res://assets/models/tevy/factory-hall.glb", -168.0, -320.0, 10.0, Vector3(26.0, 12.4, 46.0)],
		["res://assets/models/tevy/warehouse.glb", 248.0, -280.0, -16.0, Vector3(36.0, 10.0, 26.0)],
		["res://assets/models/airfield/ruined_hangar.glb", 108.0, -248.0, 8.0, Vector3(14.2, 5.2, 10.4)],
	]
	for item in extra:
		_place_weathered(item[0], Vector3(float(item[1]), 0.0, float(item[2])), float(item[3]), item[4])
		_plinth(Vector3(float(item[1]), 0.0, float(item[2])), Vector3(item[4].x * 0.7, 1.1, item[4].z * 0.55), float(item[3]))
	_place_weathered("res://assets/models/airfield/factory_facade_ruin.glb", Vector3(-36.0, 0.0, -168.0), 90.0, Vector3(24.0, 8.0, 8.0))
	_place_weathered("res://assets/models/airfield/factory_facade_ruin.glb", Vector3(156.0, 0.0, -72.0), -16.0, Vector3(24.0, 8.0, 8.0))
	_plinth(Vector3(-36.0, 0.0, -168.0), Vector3(16.0, 1.1, 6.0), 90.0)
	_plinth(Vector3(156.0, 0.0, -72.0), Vector3(16.0, 1.1, 6.0), -16.0)
	_place("res://assets/props/ph/modular_fire_escape/modular_fire_escape_1k.gltf", Vector3(78.0, 0.0, 28.0), 18.0, Vector3(4.0, 6.0, 1.2))
	_place("res://assets/props/ph/exterior_aircon_unit/exterior_aircon_unit_1k.gltf", Vector3(-110.0, 0.2, -28.0), 70.0, Vector3(1.2, 1.0, 0.8))
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in 70:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(18.0, 34.0)
		var z := -720.0 + float(i) * 12.0
		if absf(z - 28.0) < 18.0:
			continue
		var roll := i % 6
		if roll == 0:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x, z, 1.0, rng.randf_range(0.0, 360.0))
		elif roll == 1:
			_drop("res://assets/models/tevy/steel-drum.glb", x, z, 1.0, rng.randf_range(0.0, 360.0))
		elif roll == 2:
			_drop("res://assets/models/tevy/tree-stump.glb", x, z, 1.15, rng.randf_range(0.0, 360.0))
		elif roll == 3:
			_drop("res://assets/props/ph/concrete_road_barrier_02/concrete_road_barrier_02_1k.gltf", x, z, 1.0, 90.0 if side > 0.0 else -90.0)
		elif roll == 4:
			_drop("res://assets/models/tevy/dead-spruce.glb", x + side * 6.0, z, rng.randf_range(0.95, 1.35), rng.randf_range(0.0, 360.0))
		else:
			_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x, z, 1.5, rng.randf_range(0.0, 360.0))
		_drop("res://assets/models/tevy/dead-branches.glb", x + side * 1.4, z + 1.2, rng.randf_range(0.85, 1.2), rng.randf_range(0.0, 360.0))
	var yards := [
		Vector2(86.0, 36.0), Vector2(-118.0, -36.0), Vector2(132.0, 48.0), Vector2(-128.0, 148.0),
		Vector2(210.0, 168.0), Vector2(-168.0, -320.0), Vector2(248.0, -280.0), Vector2(108.0, -248.0),
		Vector2(-168.0, 108.0), Vector2(156.0, 118.0), Vector2(390.0, 280.0), Vector2(-440.0, 268.0),
	]
	for yard_item in yards:
		var yard: Vector2 = yard_item
		for n in 10:
			var ang := float(n) * 0.62
			var rad := 16.0 + float(n % 3) * 3.5
			var x: float = yard.x + cos(ang) * rad
			var z: float = yard.y + sin(ang) * rad
			_drop("res://assets/models/tevy/rubble-heap-small.glb" if n % 2 == 0 else "res://assets/models/tevy/dead-spruce.glb", x, z, 1.0 if n % 2 == 0 else 1.1, float(n * 28))
			_drop("res://assets/models/tevy/rock-outcrop.glb", x + 2.0, z - 1.5, 1.3, float(n * 19))
			_drop("res://assets/props/ph/tree_stump_02/tree_stump_02_1k.gltf", x - 1.6, z + 1.2, 1.1, float(n * 14))

func _waste_fill() -> void:
	var hubs := [
		Vector2(268.0, 46.0), Vector2(390.0, 280.0), Vector2(-430.0, -180.0), Vector2(-440.0, 268.0),
		Vector2(78.0, -148.0), Vector2(-286.0, -430.0), Vector2(200.0, 20.0), Vector2(-168.0, 108.0),
		Vector2(420.0, -120.0), Vector2(-96.0, 390.0), Vector2(156.0, 118.0), Vector2(-210.0, -70.0),
		Vector2(560.0, 220.0), Vector2(-760.0, 180.0), Vector2(240.0, 980.0), Vector2(-720.0, -620.0),
		Vector2(620.0, -280.0), Vector2(36.0, -40.0), Vector2(-40.0, 10.0), Vector2(90.0, -320.0),
	]
	var junk := [
		"res://assets/models/tevy/wrecked-sedan.glb",
		"res://assets/models/tevy/wrecked-pickup.glb",
		"res://assets/models/tevy/burnt-truck-cab.glb",
		"res://assets/models/tevy/rubble-heap-medium.glb",
		"res://assets/models/tevy/scrap-wall-straight.glb",
		"res://assets/models/tevy/steel-drum.glb",
		"res://assets/models/tevy/steam-pipe-run.glb",
		"res://assets/models/tevy/tyre-stack.glb",
		"res://assets/models/tevy/dead-spruce.glb",
		"res://assets/models/tevy/spooky-tree.glb",
		"res://assets/models/tevy/rubble-pile-set.glb",
		"res://assets/models/tevy/corrugated-sheet-barricade-fence.glb",
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for hub_item in hubs:
		var hub: Vector2 = hub_item
		for n in 16:
			var ang := float(n) * 0.41 + rng.randf_range(-0.12, 0.12)
			var rad := 20.0 + float(n % 4) * 5.5
			var x: float = hub.x + cos(ang) * rad
			var z: float = hub.y + sin(ang) * rad
			if _blocked(x, z):
				continue
			var path: String = junk[n % junk.size()]
			_drop(path, x, z, 1.0, rng.randf_range(0.0, 360.0))
			_drop("res://assets/models/tevy/dead-branches.glb", x + 2.4, z - 1.6, 1.3, float(n * 17))
			if n % 2 == 0:
				_drop("res://assets/models/tevy/rubble-heap-small.glb", x - 2.0, z + 1.4, 1.0, float(n * 23))
	for i in 70:
		var x := rng.randf_range(-1480.0, 1320.0)
		var z := rng.randf_range(-2620.0, 2460.0)
		if _blocked(x, z) or (absf(x) < 28.0 and z > -1180.0 and z < 180.0):
			continue
		var path: String = junk[i % junk.size()]
		_drop(path, x, z, rng.randf_range(0.9, 1.15), rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/models/tevy/dead-spruce.glb", x + 6.0, z - 4.0, rng.randf_range(0.9, 1.3), rng.randf_range(0.0, 360.0))

func _ash_belts() -> void:
	var hubs := [
		Vector2(-520.0, 40.0), Vector2(480.0, 80.0), Vector2(-40.0, 360.0), Vector2(80.0, -520.0),
		Vector2(-300.0, 240.0), Vector2(320.0, -80.0), Vector2(-180.0, -640.0), Vector2(180.0, 420.0),
		Vector2(-640.0, -240.0), Vector2(540.0, -620.0), Vector2(-80.0, 780.0), Vector2(140.0, -820.0),
		Vector2(700.0, 180.0), Vector2(-700.0, 300.0), Vector2(260.0, 760.0), Vector2(-240.0, 860.0),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for hub in hubs:
		_place_weathered("res://assets/models/tevy/concrete-frame-build.glb" if int(hub.x) % 2 == 0 else "res://assets/models/tevy/abandoned-warehouse.glb", Vector3(hub.x, 0.0, hub.y), rng.randf_range(-30.0, 30.0), Vector3(22.0, 10.0, 24.0))
		_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(hub.x + 18.0, 0.0, hub.y - 12.0), rng.randf_range(0.0, 360.0), Vector3(8.0, 3.0, 8.0))
		_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(hub.x - 16.0, 0.0, hub.y + 10.0), rng.randf_range(0.0, 360.0), Vector3(3.1, 1.8, 4.8))
		_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(hub.x + 8.0, 0.0, hub.y + 16.0), rng.randf_range(0.0, 180.0), Vector3(10.0, 2.4, 2.2))
		for n in 14:
			var ang := float(n) * 0.45
			var rad := 22.0 + float(n % 4) * 4.0
			var x: float = hub.x + cos(ang) * rad
			var z: float = hub.y + sin(ang) * rad
			if _blocked(x, z):
				continue
			_drop("res://assets/models/tevy/dead-spruce.glb", x, z, rng.randf_range(1.0, 1.45), rng.randf_range(0.0, 360.0))
			_drop("res://assets/models/tevy/dead-thornbush.glb", x + 2.2, z - 1.4, rng.randf_range(0.9, 1.3), rng.randf_range(0.0, 360.0))
			if n % 3 == 0:
				_drop("res://assets/models/tevy/rubble-heap-small.glb", x - 2.0, z + 1.6, 1.0, float(n * 21))
			if n % 4 == 0:
				_drop("res://assets/models/tevy/tree-stump.glb", x + 3.4, z + 2.0, 1.15, float(n * 17))

func _broken_airfield() -> void:
	var marks := [
		["res://assets/models/tevy/wrecked-sedan.glb", -20.5, 34.0, 18.0, Vector3(3.1, 1.8, 4.8)],
		["res://assets/models/tevy/rubble-heap-medium.glb", 21.0, 36.0, 40.0, Vector3(6.0, 2.0, 6.0)],
		["res://assets/models/tevy/scrap-wall-straight.glb", -23.0, -8.0, 88.0, Vector3(8.0, 3.2, 1.2)],
		["res://assets/models/tevy/scrap-wall-straight.glb", 23.5, -18.0, 92.0, Vector3(8.0, 3.2, 1.2)],
		["res://assets/models/tevy/tyre-barrier.glb", -21.0, -34.0, 8.0, Vector3(3.2, 1.4, 1.6)],
		["res://assets/models/tevy/concrete-block-barricade.glb", 22.0, -48.0, 84.0, Vector3(2.4, 1.2, 1.0)],
		["res://assets/models/tevy/burnt-truck-cab.glb", -28.0, -72.0, 70.0, Vector3(4.2, 3.4, 6.2)],
		["res://assets/models/tevy/wrecked-pickup.glb", 27.0, -86.0, 110.0, Vector3(2.4, 1.9, 5.8)],
		["res://assets/models/tevy/rubble-heap-large.glb", -26.0, 4.0, 24.0, Vector3(8.0, 3.0, 8.0)],
		["res://assets/models/tevy/steel-drum-red.glb", 19.5, 8.0, 0.0, Vector3(0.7, 1.1, 0.7)],
		["res://assets/models/tevy/steam-pipe-run.glb", -30.0, -118.0, 8.0, Vector3(10.0, 2.4, 2.2)],
		["res://assets/models/tevy/corrugated-sheet-barricade-fence.glb", 26.0, -150.0, 90.0, Vector3(6.0, 2.4, 0.4)],
		["res://assets/models/tevy/scrap-wall-straight.glb", -42.0, -240.0, 6.0, Vector3(6.0, 2.6, 0.5)],
		["res://assets/models/tevy/scrap-wall-gate.glb", -42.0, -232.0, 6.0, Vector3(4.0, 2.8, 0.6)],
		["res://assets/models/tevy/rock-outcrop.glb", 48.0, -70.0, 20.0, Vector3(3.4, 1.6, 3.0)],
		["res://assets/models/tevy/dead-spruce.glb", -44.0, 22.0, 16.0, Vector3(1.5, 8.4, 1.5)],
		["res://assets/models/tevy/dead-spruce.glb", 46.0, 18.0, 40.0, Vector3(1.4, 8.0, 1.4)],
		["res://assets/models/tevy/spooky-tree.glb", -52.0, -150.0, 24.0, Vector3(4.0, 9.0, 4.0)],
		["res://assets/models/tevy/spooky-tree.glb", 54.0, -200.0, 50.0, Vector3(4.2, 9.2, 4.2)],
	]
	for mark in marks:
		_place(mark[0], Vector3(float(mark[1]), 0.0, float(mark[2])), float(mark[3]), mark[4])
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(628.0, 0.0, -72.0), -18.0, Vector3(24.0, 16.0, 18.0))
	_place_weathered("res://assets/models/tevy/abandoned-warehouse.glb", Vector3(612.0, 0.0, 18.0), 12.0, Vector3(22.0, 9.6, 28.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(640.0, 0.0, -48.0), 20.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(636.0, 0.0, -8.0), 70.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(648.0, 0.0, -22.0), 40.0, Vector3(3.1, 1.8, 4.8))
	_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(604.0, 0.0, -54.0), 80.0, Vector3(10.0, 2.4, 2.2))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(622.0, 0.0, -28.0), 12.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(618.0, 0.0, -88.0), 20.0, Vector3(1.5, 8.4, 1.5))
	_place("res://assets/models/tevy/dead-spruce.glb", Vector3(644.0, 0.0, 8.0), 50.0, Vector3(1.4, 7.6, 1.4))
	_place("res://assets/models/tevy/rock-outcrop.glb", Vector3(668.0, 0.0, -40.0), 16.0, Vector3(5.0, 2.4, 4.2))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(-640.0, 0.0, 420.0), 14.0, Vector3(26.0, 12.4, 42.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(-616.0, 0.0, 444.0), 0.0, Vector3(1.2, 1.8, 1.2))
	_place_weathered("res://assets/models/tevy/cooling-tower.glb", Vector3(-700.0, 0.0, -180.0), 8.0, Vector3(28.0, 36.0, 28.0))
	_place_weathered("res://assets/models/tevy/radio-mast-camp.glb", Vector3(480.0, 0.0, -820.0), -8.0, Vector3(12.6, 16.8, 11.0))
	_place_weathered("res://assets/models/tevy/workshop-building.glb", Vector3(-700.0, 0.0, 560.0), 18.0, Vector3(17.0, 8.0, 15.0))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(620.0, 0.0, 480.0), -22.0, Vector3(4.6, 10.2, 5.2))
	_place("res://assets/models/tevy/lattice-tv-tower.glb", Vector3(-180.0, 0.0, 980.0), 0.0, Vector3(8.0, 30.0, 8.0))
	_place_weathered("res://assets/models/tevy/gas-tanks.glb", Vector3(80.0, 0.0, -1400.0), 6.0, Vector3(28.0, 14.0, 18.0))
	_place_weathered("res://assets/models/tevy/derelict-railcar.glb", Vector3(-90.0, 0.0, -1440.0), 84.0, Vector3(4.0, 4.6, 20.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	for i in 48:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(17.5, 34.0)
		var z := -640.0 + float(i) * 14.0
		if absf(z - 20.0) < 16.0:
			continue
		_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, rng.randf_range(0.9, 1.35), rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x + side * 2.0, z + 1.4, 1.0, rng.randf_range(0.0, 360.0))
		if i % 4 == 0:
			_drop("res://assets/models/tevy/tree-stump.glb", x - side * 1.5, z - 2.0, 1.1, rng.randf_range(0.0, 360.0))
	for i in 36:
		var x := rng.randf_range(560.0, 760.0)
		var z := rng.randf_range(-160.0, 90.0)
		if _blocked(x, z):
			continue
		_drop("res://assets/models/tevy/dead-spruce.glb", x, z, rng.randf_range(0.9, 1.35), rng.randf_range(0.0, 360.0))
		_drop("res://assets/models/tevy/dead-thornbush.glb", x + 2.4, z - 1.6, 1.1, float(i * 17))

func _rim_yards() -> void:
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-860.0, 0.0, 640.0), 18.0, Vector3(32.0, 24.0, 22.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(-820.0, 0.0, -760.0), -12.0, Vector3(36.0, 14.0, 28.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(760.0, 0.0, 520.0), 8.0, Vector3(28.0, 22.0, 18.0))
	_place_weathered("res://assets/models/tevy/substation.glb", Vector3(740.0, 0.0, -680.0), -16.0, Vector3(24.0, 12.0, 20.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-640.0, 0.0, 980.0), 22.0, Vector3(22.0, 12.0, 18.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(160.0, 0.0, -1560.0), 6.0, Vector3(28.0, 12.0, 32.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-120.0, 0.0, 1120.0), -8.0, Vector3(32.0, 24.0, 22.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(680.0, 0.0, 980.0), 14.0, Vector3(36.0, 14.0, 28.0))
	_place("res://assets/models/tevy/tower-crane.glb", Vector3(-836.0, 0.0, 612.0), 30.0, Vector3(8.0, 28.0, 8.0))
	_place("res://assets/models/tevy/mobile-crane.glb", Vector3(732.0, 0.0, 492.0), 70.0, Vector3(6.0, 8.0, 12.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-888.0, 0.0, 662.0), 16.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(788.0, 0.0, 546.0), 28.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-792.0, 0.0, -732.0), 40.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(712.0, 0.0, -656.0), 80.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/steam-pipe-run.glb", Vector3(-612.0, 0.0, 958.0), 12.0, Vector3(10.0, 2.4, 2.2))
	_place("res://assets/models/tevy/derelict-railcar.glb", Vector3(188.0, 0.0, -1532.0), 84.0, Vector3(4.0, 4.6, 20.0))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-148.0, 0.0, 1094.0), 200.0, Vector3(4.6, 10.2, 5.2))
	_place("res://assets/models/tevy/scrap-shanty.glb", Vector3(652.0, 0.06, 956.0), 40.0, Vector3(5.6, 3.4, 6.8))
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var yards := [
		Vector2(-860.0, 640.0), Vector2(760.0, 520.0), Vector2(-820.0, -760.0), Vector2(740.0, -680.0),
		Vector2(-120.0, 1120.0), Vector2(160.0, -1560.0), Vector2(-640.0, 980.0), Vector2(680.0, 980.0),
	]
	for yard in yards:
		for n in 10:
			var ang := float(n) * 0.7 + rng.randf_range(-0.2, 0.2)
			var rad := 18.0 + float(n % 4) * 4.0
			var x: float = yard.x + cos(ang) * rad
			var z: float = yard.y + sin(ang) * rad
			_drop("res://assets/models/tevy/dead-spruce.glb" if n % 2 == 0 else "res://assets/models/tevy/spooky-tree.glb", x, z, rng.randf_range(0.9, 1.35), rng.randf_range(0.0, 360.0))
			_drop("res://assets/models/tevy/dead-thornbush.glb", x + 2.2, z - 1.4, 1.15, float(n * 19))
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x - 2.0, z + 1.6, 1.0, float(n * 27))
			if n % 3 == 0:
				_drop("res://assets/models/tevy/fallen-log.glb", x + 3.0, z + 2.0, 1.0, float(n * 33))

func _outer_belt() -> void:
	_place_weathered("res://assets/models/tevy/mixed-tenant-block.glb", Vector3(-520.0, 0.0, 240.0), 18.0, Vector3(22.0, 16.0, 16.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(500.0, 0.0, -360.0), -12.0, Vector3(32.0, 22.0, 18.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(-360.0, 0.0, -720.0), 8.0, Vector3(36.0, 14.0, 28.0))
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(430.0, 0.0, 720.0), 22.0, Vector3(24.0, 10.0, 16.0))
	_place_weathered("res://assets/models/tevy/workshop-building.glb", Vector3(-540.0, 0.0, -220.0), 64.0, Vector3(16.0, 9.0, 14.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(560.0, 0.0, 40.0), -20.0, Vector3(18.0, 10.0, 14.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(-200.0, 0.0, 860.0), 10.0, Vector3(24.0, 18.0, 16.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(180.0, 0.0, 860.0), -8.0, Vector3(42.0, 24.0, 32.0))
	_place("res://assets/models/tevy/tower-crane.glb", Vector3(-492.0, 0.0, 214.0), 30.0, Vector3(8.0, 28.0, 8.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(476.0, 0.0, -332.0), 70.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-336.0, 0.0, -692.0), 16.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(548.0, 0.0, 62.0), 0.0, Vector3(1.2, 1.8, 1.2))
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var yards := [
		Vector2(-520.0, 240.0), Vector2(500.0, -360.0), Vector2(-360.0, -720.0), Vector2(430.0, 720.0),
		Vector2(-540.0, -220.0), Vector2(560.0, 40.0), Vector2(-200.0, 860.0), Vector2(180.0, 860.0),
	]
	for yard in yards:
		for n in 16:
			var ang := float(n) * 0.42 + rng.randf_range(-0.15, 0.15)
			var rad := 16.0 + float(n % 5) * 3.4
			var x: float = yard.x + cos(ang) * rad
			var z: float = yard.y + sin(ang) * rad
			if _blocked(x, z):
				continue
			var tree := "res://assets/models/tevy/dead-spruce.glb" if n % 2 == 0 else "res://assets/models/tevy/spooky-tree.glb"
			_drop(tree, x, z, rng.randf_range(0.9, 1.4), rng.randf_range(0.0, 360.0))
			var bush := "res://assets/models/tevy/dead-thornbush.glb"
			if n % 3 == 1:
				bush = "res://assets/models/tevy/dead-thornbush.glb"
			elif n % 3 == 2:
				bush = "res://assets/models/tevy/dead-thornbush.glb"
			_drop(bush, x + 2.4, z - 1.6, 1.15, float(n * 21))
			if n % 2 == 0:
				_drop("res://assets/models/tevy/rubble-heap-small.glb", x - 2.2, z + 1.8, 1.0, float(n * 29))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(-280.0, 0.0, 420.0), 12.0, Vector3(56.0, 18.0, 16.0))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(320.0, 0.0, -500.0), -16.0, Vector3(56.0, 18.0, 16.0))
	_place_weathered("res://assets/models/tevy/primary-crusher.glb", Vector3(-700.0, 0.0, 300.0), 20.0, Vector3(24.0, 16.0, 36.0))
	_place_weathered("res://assets/models/tevy/railway-viaduct-span.glb", Vector3(300.0, 0.0, 500.0), 8.0, Vector3(22.0, 16.0, 10.0))
	_place_weathered("res://assets/models/tevy/covered-freight-wagon.glb", Vector3(-110.0, 0.0, -1380.0), 84.0, Vector3(4.0, 5.0, 18.0))
	_place_weathered("res://assets/models/tevy/flatbed-railcar.glb", Vector3(-110.0, 0.0, -1400.0), 84.0, Vector3(4.0, 3.0, 13.0))
	_place_weathered("res://assets/models/airfield/factory_facade_ruin.glb", Vector3(236.0, 0.0, 292.0), 18.0, Vector3(13.0, 19.0, 3.0))
	_place_weathered("res://assets/models/airfield/factory_facade_ruin.glb", Vector3(248.0, 0.0, 304.0), 18.0, Vector3(13.0, 19.0, 3.0))
	_place("res://assets/models/tevy/rain-water-collector.glb", Vector3(-150.0, 0.0, 96.0), 20.0, Vector3(3.2, 3.4, 3.2))
	_place("res://assets/models/tevy/housing-roof-parapet.glb", Vector3(-252.0, 16.2, 420.0), 12.0, Vector3(6.4, 5.0, 2.6))
	for i in 8:
		_drop("res://assets/models/tevy/dead-thornbush.glb", -16.5, -80.0 - float(i) * 4.2, 1.15, float(i * 17))
		_drop("res://assets/models/tevy/rubble-heap-small.glb", 16.8, -82.0 - float(i) * 4.2, 0.9, float(i * 23))
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 121
	for i in 70:
		var x := rng2.randf_range(-760.0, 680.0)
		var z := rng2.randf_range(-1900.0, 1600.0)
		if _blocked(x, z):
			continue
		_drop("res://assets/models/tevy/dead-branches.glb", x, z, rng2.randf_range(0.9, 1.4), rng2.randf_range(0.0, 360.0))
		if i % 2 == 0:
			_drop("res://assets/models/tevy/dead-branches.glb", x + 1.6, z - 1.1, rng2.randf_range(0.9, 1.3), rng2.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x - 1.4, z + 1.2, rng2.randf_range(0.85, 1.25), rng2.randf_range(0.0, 360.0))
	for spot in [Vector2(820.0, -80.0), Vector2(-780.0, 120.0), Vector2(40.0, -1120.0), Vector2(-40.0, 820.0)]:
		_drop("res://assets/models/tevy/scree-slope.glb", spot.x, spot.y, 1.0, spot.x * 0.1)

func _ruin_front() -> void:
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-132.0, 0.0, 28.0), 24.0, Vector3(22.0, 13.4, 18.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(168.0, 0.0, 36.0), -18.0, Vector3(32.0, 22.0, 18.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(-148.0, 0.0, -48.0), 12.0, Vector3(36.0, 12.0, 26.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(148.0, 0.0, -88.0), 8.0, Vector3(22.0, 16.0, 14.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-108.0, 0.0, 96.0), 30.0, Vector3(14.0, 6.0, 12.0))
	_place("res://assets/models/tevy/lattice-tv-tower.glb", Vector3(-168.0, 0.0, -120.0), 8.0, Vector3(8.0, 30.0, 8.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(42.0, 0.0, 22.0), 78.0, Vector3(3.4, 3.3, 12.2))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-54.0, 0.0, -36.0), 18.0, Vector3(22.0, 13.4, 18.0))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(52.0, 0.0, -22.0), -18.0, Vector3(22.0, 13.4, 18.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-24.0, 0.0, 16.0), 12.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/wrecked-pickup.glb", Vector3(26.0, 0.0, 12.0), 64.0, Vector3(2.4, 1.9, 5.8))
	_place("res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-22.0, 0.0, 6.0), 86.0, Vector3(8.0, 3.2, 1.2))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(-40.0, 0.0, -22.0), 110.0, Vector3(4.2, 3.4, 6.2))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(48.0, 0.0, -8.0), 16.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/substation.glb", Vector3(58.0, 0.0, 118.0), -12.0, Vector3(20.0, 10.0, 16.0))
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(36.0, 0.0, 176.0), 8.0, Vector3(22.0, 12.0, 16.0))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(-64.0, 0.0, 148.0), 20.0, Vector3(28.0, 16.0, 14.0))
	_place_weathered("res://assets/models/tevy/mixed-tenant-block.glb", Vector3(112.0, 0.0, 168.0), -14.0, Vector3(22.0, 16.0, 16.0))
	_place_weathered("res://assets/models/tevy/workshop-building.glb", Vector3(-188.0, 0.0, 72.0), 70.0, Vector3(16.0, 9.0, 14.0))
	_place_weathered("res://assets/models/tevy/mixed-tenant-block.glb", Vector3(210.0, 0.0, -140.0), 16.0, Vector3(22.0, 16.0, 16.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 140
	for i in 90:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(20.0, 58.0)
		var z := rng.randf_range(-220.0, 70.0)
		if _blocked(x, z):
			continue
		var roll := i % 5
		if roll == 0:
			_drop("res://assets/models/tevy/dead-spruce.glb", x, z, rng.randf_range(1.0, 1.45), rng.randf_range(0.0, 360.0))
		elif roll == 1:
			_drop("res://assets/models/tevy/spooky-tree.glb", x, z, rng.randf_range(0.85, 1.2), rng.randf_range(0.0, 360.0))
		elif roll == 2:
			_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, rng.randf_range(1.0, 1.4), rng.randf_range(0.0, 360.0))
		elif roll == 3:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x, z, 1.0, rng.randf_range(0.0, 360.0))
		else:
			_drop("res://assets/models/tevy/fallen-log.glb", x, z, 1.0, rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/models/tevy/dead-branches.glb", x + side * 2.2, z - 1.6, 1.25, float(i * 13))
	for i in 48:
		var x := rng.randf_range(-160.0, 170.0)
		var z := rng.randf_range(-80.0, 120.0)
		if absf(x) < 18.0 or _blocked(x, z):
			continue
		_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, rng.randf_range(0.9, 1.35), rng.randf_range(0.0, 360.0))
		if i % 2 == 0:
			_drop("res://assets/models/tevy/tree-stump.glb", x + 1.8, z + 1.2, 1.1, float(i * 19))

func _near_fill() -> void:
	var views := [
		Vector2(0.0, 20.0), Vector2(-40.0, 8.0), Vector2(70.0, -20.0), Vector2(500.0, -30.0),
		Vector2(52.0, -118.0), Vector2(62.0, 58.0), Vector2(-148.0, 92.0), Vector2(230.0, 10.0),
		Vector2(-250.0, -390.0), Vector2(-404.0, -156.0), Vector2(-424.0, 252.0), Vector2(350.0, 250.0),
	]
	var clutter := [
		"res://assets/models/tevy/rubble-heap-small.glb",
		"res://assets/models/tevy/rubble-heap-medium.glb",
		"res://assets/models/tevy/dead-branches.glb",
		"res://assets/models/tevy/tree-stump.glb",
		"res://assets/models/tevy/fallen-log.glb",
		"res://assets/models/tevy/dead-thornbush.glb",
		"res://assets/models/tevy/tyre-stack.glb",
		"res://assets/models/tevy/steel-drum.glb",
		"res://assets/models/tevy/wooden-pallet-grey.glb",
		"res://assets/models/tevy/concrete-block-barricade.glb",
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 53
	for view in views:
		for n in 14:
			var ang := rng.randf_range(0.0, TAU)
			var rad := rng.randf_range(8.0, 36.0)
			var x: float = view.x + cos(ang) * rad
			var z: float = view.y + sin(ang) * rad
			if absf(x) < 14.0 and z > -1400.0 and z < 200.0:
				continue
			if _blocked(x, z):
				continue
			var path: String = clutter[n % clutter.size()]
			_drop(path, x, z, rng.randf_range(0.85, 1.25), rng.randf_range(0.0, 360.0))
			if n % 2 == 0:
				_drop("res://assets/models/tevy/dead-spruce.glb" if n % 4 == 0 else "res://assets/models/tevy/spooky-tree.glb", x + 3.4, z - 2.2, rng.randf_range(0.9, 1.3), rng.randf_range(0.0, 360.0))
	for i in 80:
		var x := rng.randf_range(-1500.0, 1360.0)
		var z := rng.randf_range(-2640.0, 2480.0)
		if _blocked(x, z) or (absf(x) < 26.0 and z > -1420.0 and z < 220.0):
			continue
		_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, rng.randf_range(0.9, 1.4), rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x + 2.0, z - 1.5, 1.0, float(i * 13))
		if i % 4 == 0:
			_drop("res://assets/models/tevy/spooky-tree.glb", x - 2.4, z + 1.8, rng.randf_range(0.85, 1.25), rng.randf_range(0.0, 360.0))

func _vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var trees := [
		"res://assets/models/tevy/dead-spruce.glb",
		"res://assets/models/tevy/dead-spruce.glb",
		"res://assets/models/tevy/spooky-tree.glb",
	]
	for cluster in 130:
		var cx := rng.randf_range(-240.0, 240.0)
		var cz := rng.randf_range(-420.0, 220.0)
		if _blocked(cx, cz):
			continue
		for _n in rng.randi_range(5, 9):
			var x := cx + rng.randf_range(-7.0, 7.0)
			var z := cz + rng.randf_range(-7.0, 7.0)
			if _blocked(x, z) or (absf(x) < 7.2 and z > -560.0 and z < 70.0):
				continue
			var pos := Vector3(x, host._island_height(x, z), z)
			if pos.y < 64.0:
				continue
			var path: String = trees[rng.randi_range(0, trees.size() - 1)]
			host._instance_model(path, pos, Vector3.ONE * rng.randf_range(0.95, 1.5), rng.randf_range(0.0, 360.0))
			if rng.randf() < 0.45:
				host._instance_model("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", pos + Vector3(1.2, 0.0, -0.8), Vector3.ONE * rng.randf_range(1.3, 1.9), rng.randf_range(0.0, 360.0))
	for cluster in 168:
		var cx := rng.randf_range(-1540.0, 1400.0)
		var cz := rng.randf_range(-2680.0, 2520.0)
		if _blocked(cx, cz):
			continue
		var count := rng.randi_range(4, 8)
		for _n in count:
			var x := cx + rng.randf_range(-9.0, 9.0)
			var z := cz + rng.randf_range(-9.0, 9.0)
			if _blocked(x, z):
				continue
			var path: String = trees[rng.randi_range(0, trees.size() - 1)]
			var scale := rng.randf_range(0.8, 1.45)
			var pos := Vector3(x, host._island_height(x, z), z)
			if pos.y < 62.0:
				continue
			host._instance_model(path, pos, Vector3.ONE * scale, rng.randf_range(0.0, 360.0))
	for i in 36:
		var x := rng.randf_range(-1480.0, 1340.0)
		var z := rng.randf_range(-2580.0, 2420.0)
		if _blocked(x, z):
			continue
		var pos := Vector3(x, host._island_height(x, z), z)
		if pos.y < 62.0:
			continue
		host._instance_model("res://assets/models/tevy/tree-stump.glb", pos, Vector3.ONE * rng.randf_range(0.9, 1.25), rng.randf_range(0.0, 360.0))
	for i in 280:
		var x := rng.randf_range(-1500.0, 1360.0)
		var z := rng.randf_range(-2560.0, 2400.0)
		if _blocked(x, z):
			continue
		var pos := Vector3(x, host._island_height(x, z), z)
		if pos.y < 62.0:
			continue
		var bush := "res://assets/models/tevy/dead-thornbush.glb"
		if i % 3 == 1:
			bush = "res://assets/models/tevy/dead-thornbush.glb"
		elif i % 3 == 2:
			bush = "res://assets/models/tevy/dead-thornbush.glb"
		var scale := rng.randf_range(0.95, 1.45)
		host._instance_model(bush, pos, Vector3.ONE * scale, rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			host._instance_model("res://assets/models/tevy/dead-branches.glb", pos + Vector3(0.6, 0.0, -0.4), Vector3.ONE * rng.randf_range(1.0, 1.5), rng.randf_range(0.0, 360.0))
	for i in 280:
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var z := rng.randf_range(-960.0, 150.0)
		if rng.randf() < 0.38:
			continue
		var x := side * rng.randf_range(15.5, 42.0)
		var pos := Vector3(x, host._island_height(x, z), z)
		var growth := "res://assets/models/tevy/dead-branches.glb"
		if i % 4 == 1:
			growth = "res://assets/models/tevy/dead-thornbush.glb"
		elif i % 4 == 2:
			growth = "res://assets/models/tevy/dead-thornbush.glb"
		host._instance_model(growth, pos, Vector3.ONE * rng.randf_range(0.85, 1.4), rng.randf_range(0.0, 360.0))
		if i % 5 == 0:
			host._instance_model("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", pos + Vector3(side * 0.8, 0.0, 0.3), Vector3.ONE * 1.35, rng.randf_range(0.0, 360.0))
	for i in 110:
		var x := rng.randf_range(-360.0, 360.0)
		var z := rng.randf_range(-700.0, 360.0)
		if _blocked(x, z):
			continue
		var pos := Vector3(x, host._island_height(x, z), z)
		host._instance_model("res://assets/props/ph/tree_stump_01/tree_stump_01_1k.gltf", pos, Vector3.ONE * rng.randf_range(0.9, 1.3), rng.randf_range(0.0, 360.0))
	for i in 140:
		var x := rng.randf_range(-400.0, 400.0)
		var z := rng.randf_range(-760.0, 400.0)
		if _blocked(x, z):
			continue
		var log_pos := Vector3(x, host._island_height(x, z), z)
		if log_pos.y >= 66.0 and i % 3 == 0:
			host._instance_model("res://assets/models/tevy/fallen-log.glb", log_pos, Vector3.ONE * rng.randf_range(0.85, 1.15), rng.randf_range(0.0, 360.0))
	for i in 140:
		var x := rng.randf_range(-400.0, 400.0)
		var z := rng.randf_range(-760.0, 400.0)
		if _blocked(x, z):
			continue
		var pos := Vector3(x, host._island_height(x, z), z)
		if pos.y < 62.0:
			continue
		host._instance_model("res://assets/models/tevy/dead-branches.glb", pos, Vector3.ONE * rng.randf_range(1.0, 1.6), rng.randf_range(0.0, 360.0))
	for i in 220:
		var x := rng.randf_range(-1480.0, 1340.0)
		var z := rng.randf_range(-2560.0, 2400.0)
		if _blocked(x, z):
			continue
		var pos := Vector3(x, host._island_height(x, z), z)
		if pos.y < 63.0:
			continue
		host._instance_model("res://assets/models/tevy/dead-branches.glb", pos, Vector3.ONE * rng.randf_range(0.7, 1.15), rng.randf_range(0.0, 360.0))
		if i % 2 == 0:
			host._instance_model("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", pos + Vector3(0.7, 0.0, -0.4), Vector3.ONE * rng.randf_range(1.2, 1.8), rng.randf_range(0.0, 360.0))
	for i in 220:
		var x := rng.randf_range(-1460.0, 1320.0)
		var z := rng.randf_range(-2540.0, 2380.0)
		if _blocked(x, z):
			continue
		var pos := Vector3(x, host._island_height(x, z), z)
		if pos.y < 64.0:
			continue
		host._instance_model("res://assets/models/tevy/dead-spruce.glb", pos, Vector3.ONE * rng.randf_range(0.85, 1.35), rng.randf_range(0.0, 360.0))
		if i % 2 == 0:
			host._instance_model("res://assets/models/tevy/tree-stump.glb", pos + Vector3(2.4, 0.0, -1.6), Vector3.ONE * rng.randf_range(0.8, 1.2), rng.randf_range(0.0, 360.0))

func _far_rim() -> void:
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(-1040.0, 0.0, 220.0), 16.0, Vector3(56.0, 18.0, 16.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(980.0, 0.0, -160.0), -14.0, Vector3(42.0, 24.0, 32.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(-920.0, 0.0, -1180.0), 10.0, Vector3(26.0, 12.4, 42.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(860.0, 0.0, 1280.0), -8.0, Vector3(36.0, 14.0, 28.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-240.0, 0.0, 1480.0), 12.0, Vector3(32.0, 24.0, 22.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(280.0, 0.0, -1880.0), 4.0, Vector3(28.0, 12.0, 32.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(-1080.0, 0.0, 860.0), 18.0, Vector3(24.0, 18.0, 16.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(1020.0, 0.0, 740.0), -20.0, Vector3(18.0, 10.0, 14.0))
	_place_weathered("res://assets/models/tevy/primary-crusher.glb", Vector3(-760.0, 0.0, 1320.0), 22.0, Vector3(24.0, 16.0, 36.0))
	_place_weathered("res://assets/models/tevy/cooling-tower.glb", Vector3(740.0, 0.0, -1420.0), 8.0, Vector3(28.0, 36.0, 28.0))
	_place("res://assets/models/tevy/tower-crane.glb", Vector3(-1008.0, 0.0, 188.0), 28.0, Vector3(8.0, 28.0, 8.0))
	_place("res://assets/models/tevy/lattice-tv-tower.glb", Vector3(-210.0, 0.0, 1524.0), 0.0, Vector3(8.0, 30.0, 8.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(948.0, 0.0, -132.0), 64.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/covered-freight-wagon.glb", Vector3(312.0, 0.0, -1848.0), 84.0, Vector3(4.0, 5.0, 18.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-888.0, 0.0, -1148.0), 20.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(828.0, 0.0, 1248.0), 200.0, Vector3(4.6, 10.2, 5.2))
	var rng := RandomNumberGenerator.new()
	rng.seed = 211
	var yards := [
		Vector2(-1040.0, 220.0), Vector2(980.0, -160.0), Vector2(-920.0, -1180.0), Vector2(860.0, 1280.0),
		Vector2(-240.0, 1480.0), Vector2(280.0, -1880.0), Vector2(-1080.0, 860.0), Vector2(1020.0, 740.0),
		Vector2(-760.0, 1320.0), Vector2(740.0, -1420.0),
	]
	for yard in yards:
		for n in 14:
			var ang := float(n) * 0.48 + rng.randf_range(-0.16, 0.16)
			var rad := 18.0 + float(n % 5) * 3.6
			var x: float = yard.x + cos(ang) * rad
			var z: float = yard.y + sin(ang) * rad
			if _blocked(x, z):
				continue
			var tree := "res://assets/models/tevy/dead-spruce.glb" if n % 2 == 0 else "res://assets/models/tevy/spooky-tree.glb"
			_drop(tree, x, z, rng.randf_range(0.95, 1.4), rng.randf_range(0.0, 360.0))
			var bush := "res://assets/models/tevy/dead-thornbush.glb" if n % 2 == 0 else "res://assets/models/tevy/dead-thornbush.glb"
			_drop(bush, x + 2.2, z - 1.5, 1.15, float(n * 17))
			if n % 3 == 0:
				_drop("res://assets/models/tevy/rubble-heap-small.glb", x - 2.0, z + 1.6, 1.0, float(n * 23))
			if n % 4 == 0:
				_drop("res://assets/models/tevy/dead-branches.glb", x + 1.2, z + 2.4, 1.2, float(n * 11))

func _yard_thicken() -> void:
	var spots := [
		Vector2(-430.0, 258.0), Vector2(-286.0, -430.0), Vector2(268.0, 46.0), Vector2(390.0, 280.0),
		Vector2(-148.0, 20.0), Vector2(48.0, 24.0), Vector2(-70.0, 8.0), Vector2(70.0, -120.0),
		Vector2(-168.0, 108.0), Vector2(156.0, 118.0), Vector2(0.0, 70.0), Vector2(-40.0, -40.0),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 307
	for spot in spots:
		for n in 12:
			var ang := float(n) * 0.55 + rng.randf_range(-0.2, 0.2)
			var rad := 6.0 + float(n % 4) * 2.8
			var x: float = spot.x + cos(ang) * rad
			var z: float = spot.y + sin(ang) * rad
			if absf(x) < 15.0 and z > -200.0 and z < 90.0:
				continue
			if _blocked(x, z):
				continue
			var roll := n % 6
			if roll == 0:
				_drop("res://assets/models/tevy/dead-spruce.glb", x, z, rng.randf_range(1.0, 1.4), rng.randf_range(0.0, 360.0))
			elif roll == 1:
				_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, rng.randf_range(1.05, 1.4), rng.randf_range(0.0, 360.0))
			elif roll == 2:
				_drop("res://assets/models/tevy/rubble-heap-medium.glb", x, z, 1.0, rng.randf_range(0.0, 360.0))
			elif roll == 3:
				_drop("res://assets/models/tevy/dead-branches.glb", x, z, rng.randf_range(1.1, 1.5), rng.randf_range(0.0, 360.0))
			elif roll == 4:
				_drop("res://assets/models/tevy/fallen-log.glb", x, z, 1.05, rng.randf_range(0.0, 360.0))
			else:
				_drop("res://assets/models/tevy/dead-branches.glb", x, z, rng.randf_range(1.1, 1.45), rng.randf_range(0.0, 360.0))
			if n % 2 == 0:
				_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x + 1.4, z - 1.1, 1.2, float(n * 29))

func _broken_strip() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 419
	for i in 46:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(8.4, 16.5)
		var z := 70.0 - float(i) * 18.0 + rng.randf_range(-4.0, 4.0)
		var roll := i % 5
		if roll == 0:
			_drop("res://assets/models/tevy/rubble-heap-medium.glb", x, z, rng.randf_range(0.9, 1.3), rng.randf_range(0.0, 360.0))
		elif roll == 1:
			_drop("res://assets/models/tevy/dead-branches.glb", x, z, rng.randf_range(1.15, 1.6), rng.randf_range(0.0, 360.0))
		elif roll == 2:
			_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, rng.randf_range(1.0, 1.35), rng.randf_range(0.0, 360.0))
		elif roll == 3:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x, z, 1.05, rng.randf_range(0.0, 360.0))
		else:
			_drop("res://assets/models/tevy/dead-branches.glb", x, z, rng.randf_range(1.1, 1.5), rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x + side * 1.6, z + 2.2, 1.25, float(i * 13))
		if i % 7 == 0:
			_drop("res://assets/models/tevy/dead-spruce.glb", side * rng.randf_range(18.0, 24.0), z, rng.randf_range(0.95, 1.25), rng.randf_range(0.0, 360.0))
		if i % 4 == 0:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", side * rng.randf_range(5.6, 8.2), z + 3.0, rng.randf_range(0.7, 1.0), rng.randf_range(0.0, 360.0))

func _hollow_fill() -> void:
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-118.0, 0.0, -86.0), 18.0, Vector3(22.0, 13.4, 18.0))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(126.0, 0.0, -96.0), -12.0, Vector3(42.0, 16.0, 14.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(-96.0, 0.0, 168.0), 8.0, Vector3(32.0, 12.0, 24.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(104.0, 0.0, 156.0), -20.0, Vector3(28.0, 20.0, 18.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-320.0, 0.0, -40.0), 14.0, Vector3(18.0, 10.0, 14.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(340.0, 0.0, -60.0), -8.0, Vector3(22.0, 16.0, 14.0))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(-78.0, 0.06, -48.0), 30.0, Vector3(5.6, 3.4, 6.8))
	_place_weathered("res://assets/models/tevy/scrap-shanty.glb", Vector3(88.0, 0.06, -36.0), 200.0, Vector3(5.6, 3.4, 6.8))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(-102.0, 0.05, 24.0), 40.0, Vector3(4.6, 10.2, 5.2))
	var rng := RandomNumberGenerator.new()
	rng.seed = 523
	var belts := [
		Vector2(-70.0, 10.0), Vector2(74.0, -20.0), Vector2(-140.0, -40.0), Vector2(150.0, 40.0),
		Vector2(-200.0, 20.0), Vector2(210.0, -40.0), Vector2(-60.0, 120.0), Vector2(70.0, 130.0),
		Vector2(-250.0, 140.0), Vector2(260.0, 160.0), Vector2(-180.0, -200.0), Vector2(190.0, -260.0),
		Vector2(-40.0, -240.0), Vector2(36.0, -280.0), Vector2(-300.0, 80.0), Vector2(310.0, 90.0),
	]
	for belt in belts:
		for n in 10:
			var ang := float(n) * 0.62 + rng.randf_range(-0.2, 0.2)
			var rad := 5.0 + float(n % 4) * 2.4
			var x: float = belt.x + cos(ang) * rad
			var z: float = belt.y + sin(ang) * rad
			if absf(x) < 17.0 and z > -200.0 and z < 90.0:
				continue
			if _blocked(x, z):
				continue
			var roll := n % 5
			if roll == 0:
				_drop("res://assets/models/tevy/dead-spruce.glb", x, z, rng.randf_range(0.95, 1.4), rng.randf_range(0.0, 360.0))
			elif roll == 1:
				_drop("res://assets/models/tevy/spooky-tree.glb", x, z, rng.randf_range(0.9, 1.25), rng.randf_range(0.0, 360.0))
			elif roll == 2:
				_drop("res://assets/models/tevy/dead-thornbush.glb", x, z, 1.15, rng.randf_range(0.0, 360.0))
			elif roll == 3:
				_drop("res://assets/models/tevy/rubble-heap-small.glb", x, z, 1.0, rng.randf_range(0.0, 360.0))
			else:
				_drop("res://assets/models/tevy/dead-branches.glb", x, z, rng.randf_range(1.1, 1.5), rng.randf_range(0.0, 360.0))

func _widened_rim() -> void:
	_place_weathered("res://assets/models/tevy/mixed-tenant-block.glb", Vector3(-1180.0, 0.0, -240.0), 18.0, Vector3(28.0, 16.0, 18.0))
	_place_weathered("res://assets/models/tevy/workshop-building.glb", Vector3(-1120.0, 0.0, 40.0), -12.0, Vector3(18.0, 10.0, 16.0))
	_place_weathered("res://assets/models/tevy/abandoned-hospital-set.glb", Vector3(980.0, 0.0, 80.0), 8.0, Vector3(16.0, 8.0, 12.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(960.0, 0.0, -520.0), -16.0, Vector3(32.0, 12.0, 24.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-420.0, 0.0, 1680.0), 10.0, Vector3(28.0, 20.0, 18.0))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(360.0, 0.0, -1760.0), -8.0, Vector3(42.0, 16.0, 14.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-980.0, 0.0, 980.0), 22.0, Vector3(18.0, 10.0, 14.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(980.0, 0.0, 1100.0), -14.0, Vector3(22.0, 16.0, 14.0))
	_place("res://assets/models/tevy/concrete-frame-build.glb", Vector3(-860.0, 0.0, -860.0), 24.0, Vector3(16.0, 8.0, 8.0))
	_place("res://assets/models/tevy/scrap-wall-lookout.glb", Vector3(900.0, 0.0, 420.0), 200.0, Vector3(4.6, 8.0, 4.6))
	_place("res://assets/models/tevy/scrap-wall-lookout.glb", Vector3(-900.0, 0.0, 640.0), 30.0, Vector3(5.0, 9.0, 5.0))
	_place("res://assets/models/tevy/rain-water-collector.glb", Vector3(-840.0, 0.0, 610.0), 12.0, Vector3(2.4, 2.2, 2.4))
	_place("res://assets/models/tevy/derelict-railcar.glb", Vector3(760.0, 0.0, -980.0), 78.0, Vector3(4.0, 4.6, 20.0))
	_place("res://assets/models/tevy/rain-water-collector.glb", Vector3(-760.0, 0.0, -40.0), 16.0, Vector3(3.2, 3.4, 3.2))
	_place("res://assets/models/tevy/burn-barrel.glb", Vector3(820.0, 0.0, 160.0), 0.0, Vector3(2.2, 0.6, 2.2))
	var rng := RandomNumberGenerator.new()
	rng.seed = 811
	for i in 70:
		var x := rng.randf_range(-1520.0, 1380.0)
		var z := rng.randf_range(-2680.0, 2520.0)
		if absf(x) < 80.0 and z > -200.0 and z < 120.0:
			continue
		if _blocked(x, z):
			continue
		var y: float = host._island_height(x, z)
		if y < 70.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		if i % 3 == 1:
			path = "res://assets/models/tevy/spooky-tree.glb"
		elif i % 3 == 2:
			path = "res://assets/models/tevy/dead-thornbush.glb"
		host._instance_model(path, Vector3(x, y, z), Vector3.ONE * rng.randf_range(0.9, 1.4), rng.randf_range(0.0, 360.0))

func _basin_rim() -> void:
	var rim := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", 452.0, -118.0, 24.0, Vector3(18.0, 12.0, 14.0)],
		["res://assets/models/tevy/scrap-shanty.glb", 468.0, 28.0, 200.0, Vector3(5.6, 3.4, 6.8)],
		["res://assets/models/tevy/watchtower-scrap.glb", 438.0, 46.0, 40.0, Vector3(4.6, 10.2, 5.2)],
		["res://assets/models/tevy/rubble-heap-large.glb", 486.0, -78.0, 16.0, Vector3(8.0, 3.0, 8.0)],
		["res://assets/models/tevy/wrecked-bus.glb", 430.0, -64.0, 70.0, Vector3(3.4, 3.3, 12.2)],
		["res://assets/models/tevy/rubble-heap-medium.glb", 512.0, -8.0, 22.0, Vector3(6.0, 2.0, 6.0)],
	]
	for item in rim:
		var x := float(item[1])
		var z := float(item[2])
		var y: float = host._island_height(x, z)
		if y < 68.0:
			continue
		_place_weathered(str(item[0]), Vector3(x, 0.0, z), float(item[3]), item[4])
	_drop("res://assets/models/tevy/dead-spruce.glb", 470.0, -20.0, 1.25, 12.0)
	_drop("res://assets/models/tevy/spooky-tree.glb", 446.0, 8.0, 1.15, 40.0)
	_drop("res://assets/models/tevy/dead-spruce.glb", 505.0, 18.0, 1.2, 80.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 478.0, 52.0, 1.2, 10.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 458.0, -36.0, 1.15, 55.0)

func _hangar_ruin() -> void:
	var bits := [
		["res://assets/models/tevy/rubble-heap-small.glb", Vector3(-7.4, 0.0, 58.5), 1.1, 20.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", Vector3(7.6, 0.0, 46.5), 0.85, 70.0],
		["res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf", Vector3(-8.2, 0.0, 44.0), 0.7, 40.0],
		["res://assets/models/tevy/fallen-log.glb", Vector3(6.8, 0.0, 60.2), 0.8, 100.0],
		["res://assets/models/tevy/dead-branches.glb", Vector3(-6.2, 0.0, 41.5), 1.1, 15.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(8.0, 0.0, 55.0), 1.0, 50.0],
		["res://assets/props/ph/Barrel_02/Barrel_02_1k.gltf", Vector3(-8.4, 0.0, 60.4), 1.0, 20.0],
		["res://assets/props/ph/wooden_military_crate/wooden_military_crate_1k.gltf", Vector3(8.2, 0.0, 59.6), 1.15, 35.0],
		["res://assets/models/tevy/pine-supply-crate-broken.glb", Vector3(-6.6, 0.0, 47.2), 0.9, 18.0],
		["res://assets/models/tevy/rubble-heap-small.glb", Vector3(5.4, 0.0, 61.2), 0.8, 70.0],
		["res://assets/models/tevy/steel-drum.glb", Vector3(8.6, 0.0, 43.5), 0.7, 0.0],
		["res://assets/models/tevy/dead-branches.glb", Vector3(-8.8, 0.0, 51.0), 1.1, 40.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", Vector3(7.2, 0.0, 50.5), 0.7, 24.0],
		["res://assets/props/ph/metal_trash_can/metal_trash_can_1k.gltf", Vector3(-4.2, 0.0, 57.4), 1.0, 10.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", Vector3(3.6, 0.0, 44.8), 1.1, 30.0],
		["res://assets/props/ph/cement_bag/cement_bag_1k.gltf", Vector3(-5.5, 0.0, 54.2), 1.2, 18.0],
		["res://assets/models/tevy/rubble-heap-large.glb", Vector3(-8.6, 0.0, 52.0), 0.55, 12.0],
		["res://assets/models/tevy/pine-supply-crate-broken.glb", Vector3(6.4, 0.0, 52.8), 1.0, 48.0],
		["res://assets/props/ph/Barrel_02/Barrel_02_1k.gltf", Vector3(7.8, 0.0, 48.2), 1.0, 8.0],
		["res://assets/models/tevy/steel-drum.glb", Vector3(-7.6, 0.0, 49.4), 0.85, 22.0],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-8.8, 0.0, 42.6), 1.15, 30.0],
		["res://assets/models/tevy/dead-branches.glb", Vector3(8.4, 0.0, 41.2), 1.2, 64.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", Vector3(-4.8, 0.0, 62.2), 0.9, 16.0],
		["res://assets/models/tevy/rubble-heap-large.glb", Vector3(3.6, 0.0, 62.4), 0.42, 40.0],
		["res://assets/models/tevy/fallen-log.glb", Vector3(-1.2, 0.0, 61.6), 0.7, 88.0],
	]
	for bit in bits:
		var pos: Vector3 = bit[1]
		pos.y = 80.16
		var node: Node3D = host._instance_model(bit[0], pos, Vector3.ONE * float(bit[2]), float(bit[3]))
		if node:
			_weather(node)

func _spawn_scatter() -> void:
	var bits := [
		["res://assets/models/tevy/rubble-heap-large.glb", Vector3(-24.0, 0.0, 28.0), 18.0, Vector3(8.0, 3.0, 8.0)],
		["res://assets/models/tevy/rubble-heap-medium.glb", Vector3(26.0, 0.0, 18.0), 70.0, Vector3(6.0, 2.0, 6.0)],
		["res://assets/models/tevy/rubble-pile-set.glb", Vector3(-32.0, 0.0, -6.0), 12.0, Vector3(12.0, 3.0, 8.0)],
		["res://assets/models/tevy/wrecked-sedan.glb", Vector3(29.0, 0.0, 6.0), 100.0, Vector3(3.1, 1.8, 4.8)],
		["res://assets/models/tevy/burnt-truck-cab.glb", Vector3(-31.0, 0.0, -42.0), 40.0, Vector3(4.2, 3.4, 6.2)],
		["res://assets/models/tevy/scrap-shanty.glb", Vector3(-58.0, 0.0, -18.0), 70.0, Vector3(5.6, 3.4, 6.8)],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(34.0, 0.0, -28.0), 88.0, Vector3(8.0, 3.2, 1.2)],
		["res://assets/props/ph/rock_07/rock_07_1k.gltf", Vector3(22.5, 0.0, -12.0), 20.0, Vector3(2.2, 1.2, 2.0)],
		["res://assets/models/tevy/concrete-block-barricade.glb", Vector3(-20.5, 0.0, -64.0), 8.0, Vector3(2.4, 1.2, 1.0)],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(38.0, 0.0, 32.0), 30.0, Vector3(3.4, 1.6, 3.0)],
		["res://assets/models/tevy/dead-spruce.glb", Vector3(-36.0, 0.0, 8.0), 16.0, Vector3(1.5, 8.4, 1.5)],
		["res://assets/models/tevy/spooky-tree.glb", Vector3(42.0, 0.0, -52.0), 40.0, Vector3(4.0, 9.0, 4.0)],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(-22.0, 0.0, 14.0), 10.0, Vector3(1.6, 1.4, 1.6)],
		["res://assets/models/tevy/dead-thornbush.glb", Vector3(24.0, 0.0, -4.0), 50.0, Vector3(1.5, 1.3, 1.5)],
		["res://assets/models/tevy/dead-branches.glb", Vector3(-19.5, 0.0, 2.0), 0.0, Vector3(2.4, 0.8, 2.4)],
		["res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", Vector3(20.5, 0.0, 24.0), 20.0, Vector3(1.6, 0.9, 1.6)],
		["res://assets/models/tevy/fallen-log.glb", Vector3(-27.0, 0.0, 46.0), 80.0, Vector3(6.0, 0.6, 0.8)],
		["res://assets/models/tevy/steel-drum.glb", Vector3(21.0, 0.0, 40.0), 0.0, Vector3(0.7, 1.1, 0.7)],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(-16.8, 0.0, 32.0), 28.0, Vector3(3.2, 1.2, 2.8)],
		["res://assets/models/tevy/wrecked-pickup.glb", Vector3(15.2, 0.0, 31.0), 118.0, Vector3(2.4, 1.9, 5.8)],
		["res://assets/models/tevy/burn-barrel.glb", Vector3(-13.2, 0.0, 26.0), 0.0, Vector3(0.8, 1.2, 0.8)],
		["res://assets/models/tevy/rock-outcrop.glb", Vector3(15.6, 0.0, 22.0), 40.0, Vector3(2.0, 1.1, 1.8)],
		["res://assets/models/tevy/concrete-block-barricade.glb", Vector3(-15.4, 0.0, 16.0), 12.0, Vector3(2.4, 1.2, 1.0)],
		["res://assets/models/tevy/rubble-heap-small.glb", Vector3(14.6, 0.0, 12.0), 60.0, Vector3(3.4, 1.4, 3.2)],
		["res://assets/models/tevy/scrap-wall-straight.glb", Vector3(-16.2, 0.0, 4.0), 86.0, Vector3(8.0, 3.2, 1.2)],
		["res://assets/models/tevy/wrecked-sedan.glb", Vector3(16.4, 0.0, -8.0), 74.0, Vector3(3.1, 1.8, 4.8)],
		["res://assets/models/tevy/fallen-log.glb", Vector3(-14.8, 0.0, -22.0), 18.0, Vector3(6.0, 0.6, 0.8)],
		["res://assets/models/tevy/rubble-pile-set.glb", Vector3(15.6, 0.0, -36.0), 22.0, Vector3(8.0, 2.2, 6.0)],
	]
	for bit in bits:
		_place(bit[0], bit[1], float(bit[2]), bit[3])
	var rng := RandomNumberGenerator.new()
	rng.seed = 44
	for i in 54:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(18.0, 46.0)
		var z := rng.randf_range(-220.0, 70.0)
		if _blocked(x, z) and absf(x) < 17.0:
			continue
		var bush := "res://assets/models/tevy/dead-thornbush.glb"
		if i % 3 == 1:
			bush = "res://assets/models/tevy/dead-branches.glb"
		elif i % 3 == 2:
			bush = "res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf"
		_drop(bush, x, z, rng.randf_range(1.25, 1.85), rng.randf_range(0.0, 360.0))
		if i % 2 == 0:
			_drop("res://assets/models/tevy/dead-branches.glb", x + side * 0.8, z - 1.1, rng.randf_range(1.3, 1.9), rng.randf_range(0.0, 360.0))
		if i % 3 == 0:
			_drop("res://assets/models/tevy/dead-branches.glb", side * rng.randf_range(11.2, 15.4), z + 0.6, rng.randf_range(1.2, 1.7), rng.randf_range(0.0, 360.0))
		if i % 4 == 0:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x + side * 1.6, z + 1.2, 1.0, float(i * 13))
	for i in 36:
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var x := side * rng.randf_range(12.5, 28.0)
		var z := rng.randf_range(-210.0, 52.0)
		if absf(x) < 11.0:
			continue
		_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x, z, rng.randf_range(1.05, 1.7), rng.randf_range(0.0, 360.0))
		if rng.randf() < 0.55:
			_drop("res://assets/models/tevy/dead-thornbush.glb", x + side * rng.randf_range(0.8, 2.4), z - rng.randf_range(0.6, 2.2), rng.randf_range(0.9, 1.4), rng.randf_range(0.0, 360.0))
		if rng.randf() < 0.28:
			_drop("res://assets/models/tevy/rubble-heap-small.glb", x + side * 0.6, z + 1.8, rng.randf_range(0.8, 1.15), rng.randf_range(0.0, 360.0))
	_drop("res://assets/models/tevy/rubble-heap-small.glb", 18.4, -13.2, 1.0, 20.0)
	_drop("res://assets/models/tevy/housing-facade-window.glb", -24.5, -58.0, 1.0, 78.0)
	_drop("res://assets/models/tevy/housing-facade-window.glb", 27.5, -104.0, 1.0, -82.0)
	_drop("res://assets/models/tevy/rubble-heap-medium.glb", -12.6, 36.0, 0.9, 68.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 13.2, 33.0, 1.1, 112.0)
	_drop("res://assets/models/tevy/rock-outcrop.glb", -12.4, -26.0, 1.15, 16.0)
	_drop("res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", 12.8, 8.0, 1.1, 40.0)
	_drop("res://assets/props/ph/dead_tree_trunk_02/dead_tree_trunk_02_1k.gltf", 12.4, 46.0, 1.2, 30.0)
	_drop("res://assets/props/ph/modular_airduct_rectangular_01/modular_airduct_rectangular_01_1k.gltf", -10.2, 41.0, 1.0, 34.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", -9.4, 18.0, 1.3, 10.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 9.6, 6.0, 1.25, 50.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", -9.8, -22.0, 1.2, 80.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 10.1, -44.0, 1.35, 24.0)
	_drop("res://assets/models/tevy/barricade-set.glb", -28.0, 8.0, 1.0, 58.0)
	_drop("res://assets/models/tevy/dead-branches.glb", -14.2, 38.0, 1.4, 12.0)
	_drop("res://assets/models/tevy/dead-branches.glb", 14.4, 36.5, 1.35, 40.0)
	_drop("res://assets/models/tevy/rubble-heap-small.glb", -13.6, 33.0, 0.85, 18.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 13.8, 30.0, 1.15, 55.0)
	_drop("res://assets/models/tevy/rubble-heap-medium.glb", -13.4, 34.0, 0.72, 24.0)
	_drop("res://assets/models/tevy/rubble-heap-small.glb", 13.6, 18.0, 0.8, 50.0)
	_drop("res://assets/models/tevy/dead-branches.glb", -14.0, 8.0, 1.15, 16.0)
	_drop("res://assets/models/tevy/dead-thornbush.glb", 14.2, -6.0, 1.05, 70.0)

func _near_districts() -> void:
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(-280.0, 0.0, -40.0), 14.0, Vector3(36.0, 14.0, 28.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(250.0, 0.0, 40.0), -18.0, Vector3(32.0, 24.0, 22.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(-260.0, 0.0, -320.0), 8.0, Vector3(42.0, 24.0, 32.0))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(300.0, 0.0, -280.0), -10.0, Vector3(42.0, 16.0, 14.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-320.0, 0.0, 160.0), 22.0, Vector3(22.0, 12.0, 18.0))
	_place_weathered("res://assets/models/tevy/mixed-tenant-block.glb", Vector3(280.0, 0.0, 220.0), 16.0, Vector3(28.0, 16.0, 18.0))
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(-180.0, 0.0, -520.0), 12.0, Vector3(24.0, 16.0, 18.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(340.0, 0.0, -80.0), -8.0, Vector3(22.0, 16.0, 14.0))
	_place("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-340.0, 0.0, -140.0), 24.0, Vector3(22.0, 13.4, 18.0))
	_place("res://assets/models/tevy/watchtower-scrap.glb", Vector3(210.0, 0.0, -160.0), 30.0, Vector3(4.6, 10.2, 5.2))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-190.0, 0.0, 40.0), 70.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/covered-freight-wagon.glb", Vector3(220.0, 0.0, -420.0), 80.0, Vector3(4.0, 4.4, 16.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-250.0, 0.0, -20.0), 16.0, Vector3(8.0, 3.0, 8.0))
	_place("res://assets/models/tevy/rubble-pile-set.glb", Vector3(270.0, 0.0, 20.0), 40.0, Vector3(12.0, 3.0, 8.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for i in 80:
		var x := rng.randf_range(-420.0, 420.0)
		var z := rng.randf_range(-620.0, 280.0)
		if absf(x) < 48.0 or _blocked(x, z):
			continue
		var y: float = host._island_height(x, z)
		if y < 68.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		if i % 4 == 1:
			path = "res://assets/models/tevy/spooky-tree.glb"
		elif i % 4 == 2:
			path = "res://assets/models/tevy/dead-thornbush.glb"
		elif i % 4 == 3:
			path = "res://assets/models/tevy/rock-outcrop.glb"
		host._instance_model(path, Vector3(x, y, z), Vector3.ONE * rng.randf_range(0.95, 1.5), rng.randf_range(0.0, 360.0))

func _blocked(x: float, z: float) -> bool:
	if absf(x) < 7.4 and z > -540.0 and z < 52.0:
		return true
	var pads := [
		Vector3(0.0, 0.0, 52.0),
		Vector3(-46.0, 0.0, 2.0),
		Vector3(78.0, 0.0, -148.0),
		Vector3(-92.0, 0.0, -168.0),
		Vector3(-86.0, 0.0, -62.0),
		Vector3(96.0, 0.0, 18.0),
		Vector3(36.0, 0.0, 58.0),
		Vector3(46.0, 0.0, 74.0),
		Vector3(-168.0, 0.0, 108.0),
		Vector3(156.0, 0.0, 118.0),
		Vector3(-142.0, 0.0, -248.0),
		Vector3(148.0, 0.0, -310.0),
		Vector3(-20.5, 0.0, 5.4),
		Vector3(522.0, 0.0, -32.0),
		Vector3(528.0, 0.0, -40.0),
		Vector3(-430.0, 0.0, -180.0),
		Vector3(390.0, 0.0, 280.0),
		Vector3(-440.0, 0.0, 270.0),
		Vector3(360.0, 0.0, -540.0),
		Vector3(-360.0, 0.0, -560.0),
		Vector3(300.0, 0.0, 430.0),
		Vector3(-390.0, 0.0, 40.0),
		Vector3(420.0, 0.0, -120.0),
		Vector3(-72.0, 0.0, 36.0),
		Vector3(64.0, 0.0, -18.0),
		Vector3(-210.0, 0.0, -70.0),
		Vector3(198.0, 0.0, -210.0),
		Vector3(-230.0, 0.0, 190.0),
		Vector3(118.0, 0.0, 86.0),
		Vector3(34.0, 0.0, -6.0),
		Vector3(-22.0, 0.0, 16.0),
		Vector3(26.0, 0.0, 6.0),
		Vector3(-286.0, 0.0, -430.0),
		Vector3(-318.0, 0.0, -392.0),
		Vector3(268.0, 0.0, 46.0),
		Vector3(-96.0, 0.0, 390.0),
		Vector3(310.0, 0.0, -430.0),
		Vector3(-340.0, 0.0, 80.0),
		Vector3(-520.0, 0.0, 40.0),
		Vector3(480.0, 0.0, 80.0),
		Vector3(-40.0, 0.0, 360.0),
		Vector3(80.0, 0.0, -520.0),
		Vector3(-300.0, 0.0, 240.0),
		Vector3(320.0, 0.0, -80.0),
		Vector3(-180.0, 0.0, -640.0),
		Vector3(180.0, 0.0, 420.0),
		Vector3(-640.0, 0.0, -240.0),
		Vector3(540.0, 0.0, -620.0),
		Vector3(-80.0, 0.0, 780.0),
		Vector3(140.0, 0.0, -820.0),
		Vector3(700.0, 0.0, 180.0),
		Vector3(-700.0, 0.0, 300.0),
		Vector3(260.0, 0.0, 760.0),
		Vector3(-240.0, 0.0, 860.0),
	]
	for pad in pads:
		if Vector2(x - pad.x, z - pad.z).length() < 14.0:
			return true
	return false

func _place_weathered(path: String, pos: Vector3, yaw: float, size: Vector3) -> void:
	var lift := pos.y
	pos.y = host._island_height(pos.x, pos.z) + lift
	var scale := Vector3.ONE
	if path.ends_with("cooling-tower.glb"):
		scale = Vector3.ONE * 0.42
		size = Vector3(36.0, 48.0, 36.0)
	elif path.ends_with("lattice-tv-tower.glb"):
		scale = Vector3.ONE * 0.16
		size = Vector3(12.0, 40.0, 12.0)
	var node: Node3D = host._instance_model(path, pos, scale, yaw)
	_break_pole(node, path, pos)
	_weather(node)
	host.seat_model(node, maxf(size.x, size.z) * 0.55)
	if node:
		pos = node.position
	host._collision_box(path.get_file(), pos + Vector3(0, size.y * 0.5, 0), size, yaw)

func _weather(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh:
			for i in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(i)
				if source == null and mesh.mesh:
					source = mesh.mesh.surface_get_material(i)
				if source is BaseMaterial3D:
					var copy := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
					copy.albedo_color = copy.albedo_color * Color(0.50, 0.50, 0.48)
					var pale := maxf(copy.albedo_color.r, maxf(copy.albedo_color.g, copy.albedo_color.b))
					if pale > 0.32:
						copy.albedo_color = copy.albedo_color.lerp(Color(0.28, 0.28, 0.26), 0.55)
					var chroma := maxf(copy.albedo_color.r, copy.albedo_color.g) - minf(copy.albedo_color.r, minf(copy.albedo_color.g, copy.albedo_color.b))
					if chroma > 0.08:
						var soot := Color(0.30, 0.29, 0.27)
						copy.albedo_color = copy.albedo_color.lerp(soot, 0.46)
					copy.roughness = maxf(copy.roughness, 0.62)
					copy.metallic = minf(copy.metallic, 0.55)
					copy.emission_enabled = false
					copy.emission_energy_multiplier = 0.0
					mesh.set_surface_override_material(i, copy)
	for child in node.get_children():
		_weather(child)

func _place(path: String, pos: Vector3, yaw_or_scale, size: Vector3, paint: bool = false) -> void:
	var lift := pos.y
	pos.y = host._island_height(pos.x, pos.z) + lift
	var scale := Vector3.ONE
	var yaw := 0.0
	if typeof(yaw_or_scale) == TYPE_VECTOR3:
		scale = yaw_or_scale
	else:
		yaw = float(yaw_or_scale)
	if path.ends_with("lattice-tv-tower.glb"):
		scale = Vector3.ONE * 0.16
		size = Vector3(12.0, 40.0, 12.0)
	elif path.ends_with("steam-stack.glb"):
		scale = Vector3.ONE * 8.0
		size = Vector3(6.4, 13.0, 6.4)
	elif path.ends_with("cooling-tower.glb"):
		scale = Vector3.ONE * 0.42
		size = Vector3(36.0, 48.0, 36.0)
	var node: Node3D = host._instance_model(path, pos, scale, yaw)
	_break_pole(node, path, pos)
	if paint:
		_paint_structure(node)
	var low_path := path.to_lower()
	if "wreck" in low_path or "truck" in low_path or "ambulance" in low_path or "helicopter" in low_path or "utility-vehicle" in low_path or "sedan" in low_path or "pickup" in low_path or "wrecked-bus" in low_path:
		_weather(node)
	if size.x > 3.5 or size.z > 3.5 or size.y > 4.0:
		host.seat_model(node, maxf(size.x, size.z) * 0.55)
		_weather(node)
		if node:
			pos = node.position
	host._collision_box(path.get_file(), pos + Vector3(0, size.y * 0.5, 0), size, yaw)

func _paint_structure(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		var key := String(mesh.name).to_lower()
		var mat_name := ""
		if mesh.mesh and mesh.mesh.get_surface_count() > 0:
			var source := mesh.get_active_material(0)
			if source:
				mat_name = String(source.resource_name).to_lower()
		mesh.material_override = _structure_material(key + " " + mat_name)
	for child in node.get_children():
		_paint_structure(child)

func _structure_material(key: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.35, 0.35, 0.35)
	if "concrete" in key or "floor" in key or "slab" in key or "step" in key:
		mat.albedo_texture = load("res://assets/textures/pbr/concrete_floor_worn_001/concrete_floor_worn_001_diff_1k.jpg")
		mat.normal_enabled = true
		mat.normal_texture = load("res://assets/textures/pbr/concrete_floor_worn_001/concrete_floor_worn_001_nor_gl_1k.jpg")
		mat.roughness = 0.9
	elif "glass" in key or "door" in key:
		mat.albedo_color = Color(0.08, 0.09, 0.08)
		mat.roughness = 0.35
		mat.metallic = 0.1
	elif "corrugated" in key or "wall" in key or "roof" in key:
		mat.albedo_texture = load("res://assets/textures/pbr/rusty_corrugated_iron/rusty_corrugated_iron_diff_1k.jpg")
		mat.normal_enabled = true
		mat.normal_texture = load("res://assets/textures/pbr/rusty_corrugated_iron/rusty_corrugated_iron_nor_gl_1k.jpg")
		mat.metallic = 0.42
		mat.roughness = 0.64
		mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	else:
		mat.albedo_texture = load("res://assets/textures/pbr/rusty_metal_02/rusty_metal_02_diff_1k.jpg")
		mat.normal_enabled = true
		mat.normal_texture = load("res://assets/textures/pbr/rusty_metal_02/rusty_metal_02_nor_gl_1k.jpg")
		mat.albedo_color = Color(0.62, 0.5, 0.4)
		mat.metallic = 0.38
		mat.roughness = 0.7
	return mat

func _outer_waste() -> void:
	var marks := [
		["res://assets/models/tevy/apartment-block.glb", -1320.0, 420.0, 14.0, Vector3(32.0, 24.0, 22.0)],
		["res://assets/models/tevy/school-building.glb", 1280.0, -240.0, -12.0, Vector3(36.0, 14.0, 28.0)],
		["res://assets/models/tevy/hospital-building.glb", -1180.0, -860.0, 8.0, Vector3(42.0, 24.0, 32.0)],
		["res://assets/models/tevy/factory-hall.glb", 1240.0, 680.0, -16.0, Vector3(26.0, 12.4, 42.0)],
		["res://assets/models/tevy/public-housing-slab.glb", -420.0, 2140.0, 10.0, Vector3(48.0, 16.0, 14.0)],
		["res://assets/models/tevy/grain-silos.glb", 460.0, -2280.0, 6.0, Vector3(24.0, 18.0, 16.0)],
		["res://assets/models/tevy/boiler-room.glb", -1280.0, 1180.0, 18.0, Vector3(20.0, 11.0, 16.0)],
		["res://assets/models/tevy/cooling-tower.glb", 1180.0, -1180.0, 8.0, Vector3(28.0, 36.0, 28.0)],
		["res://assets/models/tevy/abandoned-warehouse.glb", -1360.0, -180.0, 12.0, Vector3(22.0, 9.6, 28.0)],
		["res://assets/models/tevy/concrete-frame-build.glb", 1320.0, 180.0, -8.0, Vector3(24.0, 16.0, 18.0)],
		["res://assets/models/tevy/water-tower.glb", -980.0, 1760.0, 16.0, Vector3(6.0, 16.0, 9.5)],
		["res://assets/models/tevy/radio-mast-camp.glb", 1080.0, 1680.0, -10.0, Vector3(12.6, 16.8, 11.0)],
		["res://assets/models/tevy/cold-war-bunker-blast-door.glb", -860.0, -1680.0, 22.0, Vector3(4.2, 4.0, 4.2)],
		["res://assets/models/tevy/railway-viaduct-span.glb", 240.0, 1880.0, 8.0, Vector3(22.0, 16.0, 10.0)],
		["res://assets/models/tevy/gas-tanks.glb", -640.0, -2140.0, 12.0, Vector3(28.0, 14.0, 18.0)],
		["res://assets/models/tevy/workshop-building.glb", 1160.0, 1120.0, -14.0, Vector3(17.0, 8.0, 15.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -1100.0, -1480.0, 20.0, Vector3(22.0, 13.4, 18.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", 980.0, -1680.0, -18.0, Vector3(24.0, 16.0, 16.0)],
	]
	for mark in marks:
		var x := float(mark[1])
		var z := float(mark[2])
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(x + 18.0, 0.0, z - 12.0), 20.0, Vector3(8.0, 3.0, 8.0))
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 16.0, z + 14.0, 1.2, 30.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 12.0, z + 16.0, 1.15, 70.0)
		_drop("res://assets/models/tevy/scree-slope.glb", x - 10.0, z - 18.0, 1.0, 12.0)
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-1290.0, 0.0, 390.0), 70.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/derelict-railcar.glb", Vector3(430.0, 0.0, -2240.0), 84.0, Vector3(4.0, 4.6, 20.0))
	_place("res://assets/models/tevy/armoured-scrap-truck.glb", Vector3(1210.0, 0.0, 640.0), 24.0, Vector3(3.4, 3.2, 7.2))
	_place("res://assets/models/tevy/tower-crane.glb", Vector3(1268.0, 0.0, 710.0), 40.0, Vector3(8.0, 28.0, 8.0))
	_place("res://assets/models/tevy/covered-freight-wagon.glb", Vector3(268.0, 0.0, 1860.0), 82.0, Vector3(4.0, 5.0, 18.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	for i in 160:
		var x := rng.randf_range(-1560.0, 1420.0)
		var z := rng.randf_range(-2720.0, 2580.0)
		if absf(x) < 70.0 and z > -200.0 and z < 140.0:
			continue
		if host._island_height(x, z) < 70.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		if i % 5 == 1:
			path = "res://assets/models/tevy/spooky-tree.glb"
		elif i % 5 == 2:
			path = "res://assets/models/tevy/dead-thornbush.glb"
		elif i % 5 == 3:
			path = "res://assets/models/tevy/rock-outcrop.glb"
		elif i % 5 == 4:
			path = "res://assets/models/tevy/dead-branches.glb"
		_drop(path, x, z, rng.randf_range(1.0, 1.55), rng.randf_range(0.0, 360.0))

func _outer_sprawl() -> void:
	var marks := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", -980.0, 760.0, 18.0, Vector3(22.0, 13.4, 18.0)],
		["res://assets/models/tevy/apartment-block.glb", 1040.0, 820.0, -22.0, Vector3(32.0, 22.0, 18.0)],
		["res://assets/models/tevy/school-building.glb", -1120.0, -640.0, 12.0, Vector3(28.0, 12.0, 18.0)],
		["res://assets/models/tevy/hospital-building.glb", 1180.0, -540.0, -8.0, Vector3(40.0, 22.0, 28.0)],
		["res://assets/models/tevy/factory-hall.glb", -860.0, -1680.0, 16.0, Vector3(26.0, 12.4, 40.0)],
		["res://assets/models/tevy/warehouse.glb", 920.0, -1760.0, -20.0, Vector3(36.0, 10.0, 24.0)],
		["res://assets/models/tevy/cooling-tower.glb", -1320.0, 240.0, 0.0, Vector3(16.0, 28.0, 16.0)],
		["res://assets/models/tevy/grain-silos.glb", 1280.0, 180.0, 10.0, Vector3(16.0, 18.0, 12.0)],
		["res://assets/models/tevy/boiler-room.glb", -740.0, 1280.0, 30.0, Vector3(18.0, 12.0, 14.0)],
		["res://assets/models/tevy/public-housing-slab.glb", 760.0, 1460.0, -14.0, Vector3(28.0, 22.0, 14.0)],
		["res://assets/models/tevy/workshop-building.glb", -420.0, 980.0, 40.0, Vector3(16.0, 9.0, 12.0)],
		["res://assets/models/tevy/substation.glb", 540.0, -980.0, 8.0, Vector3(12.0, 8.0, 10.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", -1480.0, -220.0, 22.0, Vector3(24.0, 16.0, 16.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 1420.0, -1180.0, -26.0, Vector3(22.0, 13.4, 18.0)],
		["res://assets/models/tevy/workshop-building.glb", -260.0, -1980.0, 6.0, Vector3(17.0, 8.0, 15.0)],
		["res://assets/models/tevy/abandoned-warehouse.glb", 310.0, 1760.0, 18.0, Vector3(22.0, 9.6, 28.0)],
	]
	for mark in marks:
		var x := float(mark[1])
		var z := float(mark[2])
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(x + 16.0, 0.0, z - 11.0), 24.0, Vector3(7.5, 2.8, 7.5))
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 14.0, z + 12.0, 1.25, 40.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 13.0, z + 15.0, 1.15, 80.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x + 8.0, z - 14.0, 1.2, 10.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 90:
		var x := rng.randf_range(-1620.0, 1540.0)
		var z := rng.randf_range(-2780.0, 2680.0)
		if absf(x) < 90.0 and z > -240.0 and z < 180.0:
			continue
		if host._island_height(x, z) < 72.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		if i % 4 == 1:
			path = "res://assets/models/tevy/spooky-tree.glb"
		elif i % 4 == 2:
			path = "res://assets/models/tevy/dead-thornbush.glb"
		elif i % 4 == 3:
			path = "res://assets/models/tevy/rock-outcrop.glb"
		_drop(path, x, z, rng.randf_range(1.05, 1.6), rng.randf_range(0.0, 360.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-1180.0, 0.0, 980.0), 64.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/armoured-scrap-truck.glb", Vector3(1090.0, 0.0, -860.0), -30.0, Vector3(3.4, 3.2, 7.2))
	_place("res://assets/models/tevy/utility-helicopter.glb", Vector3(-640.0, 0.0, -1420.0), 48.0, Vector3(8.0, 3.4, 10.0))

func _start_landmarks() -> void:
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-82.0, 0.0, 0.0), 18.0, Vector3(16.0, 8.0, 12.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(-88.0, 0.0, -8.0), 8.0, Vector3(6.4, 13.0, 6.4))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(102.0, 0.0, -4.0), -16.0, Vector3(22.0, 13.4, 18.0))
	_place("res://assets/models/airfield/factory_facade_ruin.glb", Vector3(90.0, 0.0, -80.0), -70.0, Vector3(16.0, 10.0, 4.0), true)
	_place("res://assets/models/tevy/cooling-tower.glb", Vector3(246.0, 0.0, -430.0), 0.0, Vector3(36.0, 48.0, 36.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(-118.0, 0.0, -248.0), 12.0, Vector3(24.0, 11.0, 32.0))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(64.0, 0.0, -72.0), -22.0, Vector3(18.0, 12.0, 14.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-96.0, 0.0, -96.0), 16.0, Vector3(22.0, 15.0, 16.0))
	_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(-74.0, 0.0, -204.0), 20.0, Vector3(8.0, 3.0, 8.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	for i in 36:
		var x := rng.randf_range(-120.0, 130.0)
		var z := rng.randf_range(-260.0, 40.0)
		if absf(x) < 10.0:
			continue
		_drop("res://assets/models/tevy/fallen-log.glb" if i % 3 == 0 else "res://assets/models/tevy/dead-spruce.glb", x, z, rng.randf_range(1.0, 1.45), rng.randf_range(0.0, 360.0))

func _widened_sprawl() -> void:
	var marks := [
		["res://assets/models/tevy/public-housing-slab.glb", -1680.0, 420.0, 16.0, Vector3(36.0, 18.0, 16.0)],
		["res://assets/models/tevy/apartment-block.glb", 1620.0, 280.0, -20.0, Vector3(32.0, 22.0, 18.0)],
		["res://assets/models/tevy/hospital-building.glb", -1540.0, -980.0, 10.0, Vector3(40.0, 22.0, 28.0)],
		["res://assets/models/tevy/school-building.glb", 1480.0, -1120.0, -14.0, Vector3(32.0, 13.0, 24.0)],
		["res://assets/models/tevy/factory-hall.glb", -980.0, 1680.0, 18.0, Vector3(26.0, 12.4, 40.0)],
		["res://assets/models/tevy/warehouse.glb", 1100.0, 1880.0, -16.0, Vector3(34.0, 10.0, 24.0)],
		["res://assets/models/tevy/cooling-tower.glb", 1680.0, -240.0, 0.0, Vector3(16.0, 28.0, 16.0)],
		["res://assets/models/tevy/grain-silos.glb", -1420.0, 1480.0, 8.0, Vector3(20.0, 18.0, 14.0)],
		["res://assets/models/tevy/boiler-room.glb", 980.0, -1980.0, 24.0, Vector3(18.0, 12.0, 14.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", -1720.0, -180.0, 28.0, Vector3(24.0, 16.0, 16.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 1740.0, 980.0, -22.0, Vector3(22.0, 13.4, 18.0)],
		["res://assets/models/tevy/workshop-building.glb", -1180.0, -1680.0, 36.0, Vector3(16.0, 9.0, 12.0)],
		["res://assets/models/tevy/abandoned-hospital-set.glb", 420.0, 2140.0, 12.0, Vector3(28.0, 12.0, 22.0)],
		["res://assets/models/tevy/workshop-building.glb", -640.0, -2360.0, 8.0, Vector3(17.0, 8.0, 15.0)],
		["res://assets/models/tevy/public-housing-slab.glb", 860.0, 2480.0, -10.0, Vector3(32.0, 18.0, 14.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -280.0, 2360.0, 20.0, Vector3(22.0, 13.4, 18.0)],
		["res://assets/models/tevy/factory-hall.glb", 240.0, -2680.0, 6.0, Vector3(26.0, 12.4, 40.0)],
		["res://assets/models/tevy/warehouse.glb", -1180.0, 2280.0, 14.0, Vector3(32.0, 10.0, 24.0)],
	]
	for mark in marks:
		var x := float(mark[1])
		var z := float(mark[2])
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_place("res://assets/models/tevy/rubble-heap-large.glb", Vector3(x + 18.0, 0.0, z - 12.0), 18.0, Vector3(7.5, 2.8, 7.5))
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 16.0, z + 14.0, 1.3, 30.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 15.0, z + 16.0, 1.2, 70.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x + 9.0, z - 15.0, 1.25, 12.0)
		_drop("res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", x - 8.0, z - 10.0, 1.4, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 121
	for i in 160:
		var x := rng.randf_range(-1860.0, 1760.0)
		var z := rng.randf_range(-3120.0, 3020.0)
		if absf(x) < 110.0 and z > -280.0 and z < 200.0:
			continue
		if host._island_height(x, z) < 72.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 6:
			1:
				path = "res://assets/models/tevy/spooky-tree.glb"
			2:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			3:
				path = "res://assets/models/tevy/rock-outcrop.glb"
			4:
				path = "res://assets/models/tevy/dead-branches.glb"
			5:
				path = "res://assets/models/tevy/fallen-log.glb"
		_drop(path, x, z, rng.randf_range(1.05, 1.7), rng.randf_range(0.0, 360.0))
	_place("res://assets/models/tevy/wrecked-bus.glb", Vector3(-1620.0, 0.0, 640.0), 54.0, Vector3(3.4, 3.3, 12.2))
	_place("res://assets/models/tevy/wrecked-ambulance.glb", Vector3(1560.0, 0.0, -420.0), -40.0, Vector3(2.6, 2.4, 5.6))
	_place("res://assets/models/tevy/covered-freight-wagon.glb", Vector3(-860.0, 0.0, 2060.0), 76.0, Vector3(4.0, 4.4, 16.0))

func _postapoc_thicken() -> void:
	var near := [
		["res://assets/models/tevy/scrap-shanty.glb", -28.0, 22.0, 18.0, Vector3(6.0, 3.4, 5.0)],
		["res://assets/models/tevy/scrap-wall-straight.glb", 26.0, 8.0, 82.0, Vector3(6.4, 2.6, 1.2)],
		["res://assets/models/tevy/rubble-heap-large.glb", -22.0, -8.0, 30.0, Vector3(7.5, 2.8, 7.5)],
		["res://assets/models/tevy/wrecked-sedan.glb", 24.0, -18.0, -40.0, Vector3(2.2, 1.6, 4.6)],
		["res://assets/models/tevy/burnt-truck-cab.glb", -26.0, -42.0, 70.0, Vector3(2.6, 2.4, 3.4)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -118.0, -36.0, 24.0, Vector3(20.0, 12.0, 16.0)],
		["res://assets/models/tevy/public-housing-slab.glb", 132.0, 46.0, -18.0, Vector3(28.0, 16.0, 14.0)],
		["res://assets/models/tevy/apartment-block.glb", -146.0, 64.0, 16.0, Vector3(24.0, 18.0, 16.0)],
		["res://assets/models/tevy/school-building.glb", 168.0, -64.0, -12.0, Vector3(26.0, 12.0, 20.0)],
		["res://assets/models/tevy/grain-silos.glb", -156.0, -128.0, 8.0, Vector3(16.0, 16.0, 12.0)],
		["res://assets/models/tevy/substation.glb", 118.0, -168.0, 20.0, Vector3(14.0, 8.0, 12.0)],
		["res://assets/models/tevy/primary-crusher.glb", -188.0, -210.0, 32.0, Vector3(16.0, 10.0, 14.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", 176.0, 128.0, -24.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -210.0, 36.0, 40.0, Vector3(20.0, 12.0, 16.0)],
		["res://assets/models/tevy/factory-hall.glb", 240.0, -280.0, -16.0, Vector3(24.0, 12.0, 36.0)],
		["res://assets/models/tevy/warehouse.glb", -250.0, -300.0, 12.0, Vector3(28.0, 10.0, 22.0)],
		["res://assets/models/tevy/hospital-building.glb", 280.0, 210.0, 8.0, Vector3(36.0, 22.0, 26.0)],
		["res://assets/models/tevy/cooling-tower.glb", -320.0, -520.0, 0.0, Vector3(28.0, 40.0, 28.0)],
		["res://assets/models/tevy/boiler-room.glb", 300.0, -640.0, 18.0, Vector3(16.0, 10.0, 12.0)],
		["res://assets/models/tevy/steam-stack.glb", 312.0, -628.0, 0.0, Vector3(6.4, 13.0, 6.4)],
	]
	for mark in near:
		var x := float(mark[1])
		var z := float(mark[2])
		if absf(x) < 9.5 and z > -560.0 and z < 40.0:
			continue
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-medium.glb", x + 9.0, z - 7.0, 1.05, 24.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 11.0, z + 8.0, 1.2, 40.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 12.0, z + 10.0, 1.15, 80.0)
	var props := [
		["res://assets/props/ph/Barrel_01/Barrel_01_1k.gltf", -16.5, 14.0, 1.0, 20.0],
		["res://assets/props/ph/Barrel_01/Barrel_01_1k.gltf", -17.4, 15.1, 1.0, 70.0],
		["res://assets/props/ph/rusted_wheel_rim_02/rusted_wheel_rim_02_1k.gltf", 15.8, 6.0, 1.1, 10.0],
		["res://assets/props/ph/small_lpg_tank/small_lpg_tank_1k.gltf", -18.2, -22.0, 1.0, 0.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", 16.4, -36.0, 1.0, 8.0],
		["res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf", -19.0, 30.0, 1.3, 40.0],
		["res://assets/props/ph/modular_airduct_circular_01/modular_airduct_circular_01_1k.gltf", 18.5, -72.0, 1.0, 25.0],
		["res://assets/props/ph/industrial_wall_lamp/industrial_wall_lamp_1k.gltf", -10.4, 80.0, 1.0, 90.0],
	]
	for prop in props:
		_drop(str(prop[0]), float(prop[1]), float(prop[2]), float(prop[3]), float(prop[4]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	for i in 220:
		var x := rng.randf_range(-980.0, 940.0)
		var z := rng.randf_range(-1680.0, 720.0)
		if absf(x) < 15.0 and z > -760.0 and z < 42.0:
			continue
		if host._island_height(x, z) < 73.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 7:
			1:
				path = "res://assets/models/tevy/spooky-tree.glb"
			2:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			3:
				path = "res://assets/models/tevy/dead-branches.glb"
			4:
				path = "res://assets/models/tevy/fallen-log.glb"
			5:
				path = "res://assets/props/ph/dead_quiver_trunk/dead_quiver_trunk_1k.gltf"
			6:
				path = "res://assets/props/ph/dead_quiver_branch_01/dead_quiver_branch_01_1k.gltf"
		_drop(path, x, z, rng.randf_range(1.0, 1.65), rng.randf_range(0.0, 360.0))
	var belt := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", 190.0, -860.0, 22.0, Vector3(20.0, 12.0, 16.0)],
		["res://assets/models/tevy/housing-facade-window.glb", -200.0, -760.0, -18.0, Vector3(12.0, 8.0, 4.0)],
		["res://assets/models/tevy/scrap-wall-lookout.glb", 168.0, -780.0, 30.0, Vector3(5.0, 6.0, 5.0)],
		["res://assets/models/tevy/wrecked-bus.glb", -175.0, -700.0, 64.0, Vector3(3.4, 3.3, 12.2)],
		["res://assets/models/tevy/water-tower.glb", 250.0, -1180.0, 0.0, Vector3(6.0, 8.0, 9.5)],
	]
	for mark in belt:
		var x := float(mark[1])
		var z := float(mark[2])
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
	_wreck_shoulders()
	_midfield_ruins()

func _wreck_shoulders() -> void:
	var heli: Node3D = host._instance_model("res://assets/models/tevy/utility-helicopter.glb", Vector3(86.0, host._island_height(86.0, -210.0), -210.0), Vector3.ONE * 1.15, 118.0)
	if heli:
		heli.rotation_degrees = Vector3(-14.0, 128.0, 18.0)
		host.seat_model(heli, 6.0)
		_weather(heli)
	_place("res://assets/models/tevy/housing-facade-window.glb", Vector3(-28.0, 0.0, -54.0), 78.0, Vector3(10.0, 7.0, 3.2), true)
	_place("res://assets/models/tevy/housing-facade-window.glb", Vector3(32.0, 0.0, -108.0), -84.0, Vector3(10.0, 7.0, 3.2), true)
	_place("res://assets/models/tevy/barricade-set.glb", Vector3(-24.0, 0.0, 20.0), 58.0, Vector3(6.0, 2.2, 4.0))
	_place("res://assets/models/tevy/burnt-truck-cab.glb", Vector3(27.0, 0.0, 12.0), -36.0, Vector3(2.6, 2.4, 3.4))
	_place("res://assets/models/tevy/wrecked-sedan.glb", Vector3(-25.0, 0.0, -28.0), 112.0, Vector3(2.2, 1.6, 4.6))
	var shoulders := [
		["res://assets/models/tevy/rubble-heap-small.glb", -16.8, 18.0, 1.0, 86.0],
		["res://assets/models/tevy/dead-thornbush.glb", -17.4, 12.0, 1.15, 102.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", 17.2, -6.0, 0.9, 78.0],
		["res://assets/models/tevy/rock-outcrop.glb", -18.6, -22.0, 1.15, 20.0],
		["res://assets/models/tevy/rock-outcrop.glb", 19.2, -44.0, 1.05, 140.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", -17.8, 26.0, 1.1, 10.0],
		["res://assets/props/ph/dead_tree_trunk_02/dead_tree_trunk_02_1k.gltf", 18.4, 30.0, 1.25, 40.0],
		["res://assets/props/ph/dead_tree_trunk_02/dead_tree_trunk_02_1k.gltf", -20.2, -62.0, 1.2, 70.0],
		["res://assets/models/tevy/dead-thornbush.glb", -14.6, 8.0, 1.3, 0.0],
		["res://assets/models/tevy/dead-thornbush.glb", 14.8, -12.0, 1.2, 40.0],
		["res://assets/models/tevy/dead-thornbush.glb", -14.4, -34.0, 1.15, 80.0],
		["res://assets/models/tevy/dead-thornbush.glb", 15.1, -58.0, 1.25, 15.0],
		["res://assets/models/tevy/dead-thornbush.glb", -15.2, -78.0, 1.35, 55.0],
		["res://assets/props/ph/modular_airduct_rectangular_01/modular_airduct_rectangular_01_1k.gltf", -12.6, 40.0, 1.0, 34.0],
		["res://assets/models/tevy/concrete-utility-pole.glb", -21.0, -36.0, 1.0, 52.0],
	]
	for prop in shoulders:
		_drop(str(prop[0]), float(prop[1]), float(prop[2]), float(prop[3]), float(prop[4]))
	var pole: Node3D = host._instance_model("res://assets/models/tevy/concrete-utility-pole.glb", Vector3(20.5, host._island_height(20.5, -8.0), -8.0), Vector3.ONE, 20.0)
	if pole:
		pole.rotation_degrees = Vector3(28.0, 20.0, 16.0)

func _midfield_ruins() -> void:
	var marks := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", 86.0, -240.0, 18.0, Vector3(20.0, 12.0, 16.0)],
		["res://assets/models/tevy/apartment-block.glb", -92.0, -310.0, -14.0, Vector3(22.0, 16.0, 16.0)],
		["res://assets/models/tevy/school-building.glb", 124.0, -390.0, 10.0, Vector3(24.0, 12.0, 18.0)],
		["res://assets/models/tevy/boiler-room.glb", -136.0, -470.0, 22.0, Vector3(16.0, 9.0, 12.0)],
		["res://assets/models/tevy/public-housing-slab.glb", 74.0, -760.0, -12.0, Vector3(28.0, 16.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", -148.0, -820.0, 16.0, Vector3(24.0, 12.0, 34.0)],
		["res://assets/models/tevy/hospital-building.glb", 168.0, -980.0, 8.0, Vector3(32.0, 20.0, 24.0)],
		["res://assets/models/tevy/cooling-tower.glb", -210.0, -1120.0, 0.0, Vector3(28.0, 40.0, 28.0)],
		["res://assets/models/tevy/warehouse.glb", 240.0, -1240.0, -18.0, Vector3(26.0, 10.0, 22.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", -260.0, -1320.0, 24.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/grain-silos.glb", 310.0, -1480.0, 6.0, Vector3(16.0, 16.0, 12.0)],
		["res://assets/models/tevy/workshop-building.glb", -340.0, -1560.0, 30.0, Vector3(16.0, 8.0, 14.0)],
	]
	for mark in marks:
		var x := float(mark[1])
		var z := float(mark[2])
		if absf(x) < 28.0:
			continue
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-large.glb", x + 12.0, z - 9.0, 1.05, 20.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 14.0, z + 11.0, 1.3, 35.0)
		_drop("res://assets/props/ph/dead_quiver_trunk/dead_quiver_trunk_1k.gltf", x + 10.0, z + 13.0, 1.2, 70.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 515
	for i in 180:
		var x := rng.randf_range(-720.0, 700.0)
		var z := rng.randf_range(-1760.0, -80.0)
		if absf(x) < 18.0:
			continue
		if host._island_height(x, z) < 73.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 5:
			1:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			2:
				path = "res://assets/props/ph/dead_quiver_branch_01/dead_quiver_branch_01_1k.gltf"
			3:
				path = "res://assets/models/tevy/rock-outcrop.glb"
			4:
				path = "res://assets/models/tevy/fallen-log.glb"
		_drop(path, x, z, rng.randf_range(1.05, 1.7), rng.randf_range(0.0, 360.0))

func _ruined_plateau() -> void:
	var foreground := [
		["res://assets/models/tevy/rock-outcrop.glb", -11.6, 32.5, 0.9, 18.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", -12.4, 28.0, 0.75, 24.0],
		["res://assets/models/tevy/dead-thornbush.glb", 9.4, 38.2, 1.05, 50.0],
		["res://assets/models/tevy/rock-outcrop.glb", -16.4, 30.0, 0.9, 12.0],
		["res://assets/props/ph/rock_09/rock_09_1k.gltf", 8.6, 33.0, 1.25, 70.0],
		["res://assets/models/tevy/dead-thornbush.glb", -6.6, 31.5, 1.25, 40.0],
		["res://assets/models/tevy/dead-thornbush.glb", 8.4, 38.0, 1.2, 12.0],
		["res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf", -9.2, 27.0, 1.15, 55.0],
		["res://assets/models/tevy/rock-outcrop.glb", 9.0, 24.5, 1.05, 20.0],
		["res://assets/models/tevy/fallen-log.glb", -8.6, 22.0, 0.9, 80.0],
		["res://assets/models/tevy/rubble-heap-small.glb", 6.8, 18.5, 0.85, 30.0],
		["res://assets/models/tevy/dead-branches.glb", -7.2, 16.0, 1.2, 10.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", 8.8, 12.0, 1.0, 44.0],
		["res://assets/models/tevy/rock-outcrop.glb", -9.2, 8.5, 1.15, 62.0],
		["res://assets/models/tevy/dead-spruce.glb", 11.6, 6.0, 1.05, 25.0],
		["res://assets/models/tevy/rubble-heap-small.glb", -6.9, 3.0, 0.8, 16.0],
		["res://assets/models/tevy/dead-thornbush.glb", 7.4, -2.0, 1.15, 48.0],
		["res://assets/models/tevy/dead-thornbush.glb", -8.0, -8.0, 1.2, 8.0],
		["res://assets/props/ph/rock_07/rock_07_1k.gltf", 9.0, -14.0, 1.3, 36.0],
		["res://assets/models/tevy/fallen-log.glb", -8.8, -20.0, 0.85, 70.0],
		["res://assets/models/tevy/dead-spruce.glb", -12.4, -28.0, 1.15, 50.0],
		["res://assets/models/tevy/rubble-heap-small.glb", 7.1, -32.0, 0.9, 22.0],
		["res://assets/props/ph/dead_quiver_trunk/dead_quiver_trunk_1k.gltf", 10.6, -42.0, 1.1, 64.0],
	]
	for bit in foreground:
		_drop(str(bit[0]), float(bit[1]), float(bit[2]), float(bit[3]), float(bit[4]))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-46.0, 0.0, -78.0), 18.0, Vector3(20.0, 12.0, 16.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(86.0, 0.0, -118.0), -14.0, Vector3(24.0, 11.0, 30.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-78.0, 0.0, 86.0), 24.0, Vector3(22.0, 16.0, 16.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(108.0, 0.0, 64.0), -20.0, Vector3(24.0, 11.0, 18.0))
	_place_weathered("res://assets/models/tevy/concrete-frame-build.glb", Vector3(64.0, 0.0, 28.0), 12.0, Vector3(16.0, 12.0, 14.0))
	_place_weathered("res://assets/models/tevy/abandoned-warehouse.glb", Vector3(-96.0, 0.0, -36.0), 16.0, Vector3(22.0, 9.6, 28.0))
	var edge_rng := RandomNumberGenerator.new()
	edge_rng.seed = 77
	for i in 70:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * edge_rng.randf_range(7.4, 13.5)
		var z := edge_rng.randf_range(-240.0, 46.0)
		var path := "res://assets/props/ph/rock_07/rock_07_1k.gltf"
		match i % 4:
			1:
				path = "res://assets/props/ph/rock_09/rock_09_1k.gltf"
			2:
				path = "res://assets/models/tevy/rubble-heap-small.glb"
			3:
				path = "res://assets/models/tevy/dead-thornbush.glb"
		_drop(path, x, z, edge_rng.randf_range(0.85, 1.45), edge_rng.randf_range(0.0, 360.0))
	_drop("res://assets/models/tevy/rock-outcrop.glb", -22.0, 18.0, 1.3, 20.0)
	_drop("res://assets/models/tevy/scree-slope.glb", 28.0, -8.0, 1.1, 70.0)
	_drop("res://assets/models/tevy/rock-outcrop.glb", 34.0, -48.0, 1.45, 40.0)
	_drop("res://assets/models/tevy/cliff-face.glb", 46.0, -86.0, 0.42, 110.0)
	_drop("res://assets/models/tevy/scree-slope.glb", 118.0, -880.0, 1.4, 16.0)
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(36.0, 0.0, -700.0), 18.0, Vector3(20.0, 12.0, 16.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-48.0, 0.0, -742.0), -12.0, Vector3(22.0, 15.0, 16.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(92.0, 0.0, -690.0), 8.0, Vector3(22.0, 11.0, 28.0))
	for tree_i in 14:
		var tx := -36.0 + float(tree_i) * 7.4
		var tz := -660.0 - float(tree_i % 5) * 16.0
		if absf(tx) < 12.0:
			continue
		_drop("res://assets/models/tevy/dead-spruce.glb", tx, tz, 1.25, float(tree_i * 19))
		_drop("res://assets/models/tevy/rubble-heap-medium.glb", tx + 4.0, tz - 6.0, 1.0, float(tree_i * 11))
	_drop("res://assets/models/tevy/rock-outcrop.glb", 96.0, -860.0, 1.6, 50.0)
	_drop("res://assets/models/tevy/cliff-face.glb", 150.0, -940.0, 0.5, 24.0)
	_drop("res://assets/models/tevy/scree-slope.glb", -28.0, -960.0, 1.3, 80.0)
	var districts := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", -86.0, -48.0, 18.0, Vector3(14.0, 8.0, 12.0)],
		["res://assets/models/tevy/facade-stone-module.glb", 92.0, -36.0, -16.0, Vector3(12.0, 8.0, 6.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 68.0, -820.0, 14.0, Vector3(22.0, 13.0, 16.0)],
		["res://assets/models/tevy/factory-hall.glb", 168.0, -910.0, -12.0, Vector3(26.0, 12.0, 34.0)],
		["res://assets/models/tevy/school-building.glb", 210.0, -840.0, 8.0, Vector3(26.0, 12.0, 20.0)],
		["res://assets/models/tevy/apartment-block.glb", -78.0, -860.0, 20.0, Vector3(24.0, 18.0, 16.0)],
		["res://assets/models/tevy/boiler-room.glb", 48.0, -940.0, 26.0, Vector3(16.0, 9.0, 12.0)],
		["res://assets/models/tevy/public-housing-slab.glb", -150.0, -980.0, -10.0, Vector3(28.0, 16.0, 14.0)],
		["res://assets/models/tevy/hospital-building.glb", 260.0, -1040.0, 6.0, Vector3(32.0, 20.0, 24.0)],
		["res://assets/models/tevy/warehouse.glb", -220.0, -740.0, 18.0, Vector3(26.0, 10.0, 22.0)],
		["res://assets/models/tevy/cooling-tower.glb", 340.0, -1180.0, 0.0, Vector3(28.0, 40.0, 28.0)],
		["res://assets/models/tevy/grain-silos.glb", -310.0, -1180.0, 12.0, Vector3(16.0, 16.0, 12.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", 420.0, -640.0, -20.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/housing-facade-window.glb", -390.0, -520.0, 30.0, Vector3(14.0, 9.0, 5.0)],
		["res://assets/models/airfield/factory_facade_ruin.glb", 510.0, -980.0, -8.0, Vector3(22.0, 12.0, 8.0)],
		["res://assets/models/tevy/abandoned-hospital-set.glb", -540.0, -860.0, 16.0, Vector3(28.0, 12.0, 18.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 620.0, 240.0, 40.0, Vector3(14.0, 8.0, 12.0)],
		["res://assets/models/tevy/apartment-block.glb", -680.0, 310.0, -22.0, Vector3(24.0, 18.0, 16.0)],
		["res://assets/models/tevy/school-building.glb", 740.0, -180.0, 10.0, Vector3(26.0, 12.0, 20.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -760.0, -140.0, 28.0, Vector3(22.0, 13.0, 16.0)],
		["res://assets/models/tevy/public-housing-slab.glb", 880.0, 420.0, -14.0, Vector3(28.0, 16.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", -920.0, 180.0, 18.0, Vector3(26.0, 12.0, 34.0)],
		["res://assets/models/tevy/hospital-building.glb", 980.0, -520.0, 8.0, Vector3(32.0, 20.0, 24.0)],
		["res://assets/models/tevy/warehouse.glb", -1040.0, -360.0, -16.0, Vector3(26.0, 10.0, 22.0)],
		["res://assets/models/tevy/cooling-tower.glb", 1120.0, 80.0, 0.0, Vector3(28.0, 40.0, 28.0)],
		["res://assets/models/tevy/boiler-room.glb", -1180.0, 640.0, 24.0, Vector3(16.0, 9.0, 12.0)],
		["res://assets/models/tevy/grain-silos.glb", 1240.0, -860.0, 6.0, Vector3(16.0, 16.0, 12.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", -1280.0, -720.0, 20.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/apartment-block.glb", 360.0, 860.0, -12.0, Vector3(24.0, 18.0, 16.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -420.0, 980.0, 18.0, Vector3(22.0, 13.0, 16.0)],
		["res://assets/models/tevy/school-building.glb", 180.0, 1180.0, 8.0, Vector3(26.0, 12.0, 20.0)],
		["res://assets/models/tevy/factory-hall.glb", -160.0, -1680.0, 14.0, Vector3(26.0, 12.0, 34.0)],
		["res://assets/models/tevy/hospital-building.glb", 220.0, -1880.0, -6.0, Vector3(32.0, 20.0, 24.0)],
		["res://assets/models/tevy/warehouse.glb", -480.0, -1760.0, 20.0, Vector3(26.0, 10.0, 22.0)],
	]
	for mark in districts:
		var x := float(mark[1])
		var z := float(mark[2])
		if absf(x) < 10.0 and z > -560.0 and z < 50.0:
			continue
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-large.glb", x + 11.0, z - 8.0, 1.05, 18.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 13.0, z + 9.0, 1.25, 42.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 14.0, z + 12.0, 1.1, 70.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x - 8.0, z - 11.0, 1.2, 16.0)
	var ruin_bits := [
		["res://assets/models/tevy/rubble-heap-medium.glb", -18.0, 14.0, 40.0],
		["res://assets/models/tevy/dead-thornbush.glb", 16.5, 8.0, 70.0],
		["res://assets/models/tevy/fallen-log.glb", -17.2, -6.0, 18.0],
		["res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", 15.4, 18.0, 25.0],
	]
	for bit in ruin_bits:
		_drop(str(bit[0]), float(bit[1]), float(bit[2]), 1.0, float(bit[3]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1207
	for i in 420:
		var x := rng.randf_range(-2100.0, 2040.0)
		var z := rng.randf_range(-3400.0, 2800.0)
		if absf(x) < 10.0 and z > -560.0 and z < 60.0:
			continue
		if host._island_height(x, z) < 72.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 6:
			1:
				path = "res://assets/models/tevy/spooky-tree.glb"
			2:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			3:
				path = "res://assets/props/ph/dead_quiver_trunk/dead_quiver_trunk_1k.gltf"
			4:
				path = "res://assets/models/tevy/fallen-log.glb"
			5:
				path = "res://assets/models/tevy/rock-outcrop.glb"
		_drop(path, x, z, rng.randf_range(1.0, 1.7), rng.randf_range(0.0, 360.0))

func _outer_rim() -> void:
	var marks := [
		["res://assets/models/tevy/public-housing-slab.glb", -1980.0, 640.0, 14.0, Vector3(34.0, 18.0, 16.0)],
		["res://assets/models/tevy/hospital-building.glb", 1960.0, -860.0, -12.0, Vector3(36.0, 20.0, 26.0)],
		["res://assets/models/tevy/factory-hall.glb", -1860.0, -1680.0, 18.0, Vector3(28.0, 12.0, 36.0)],
		["res://assets/models/tevy/school-building.glb", 1780.0, 1420.0, 8.0, Vector3(28.0, 12.0, 22.0)],
		["res://assets/models/tevy/apartment-block.glb", -420.0, 3120.0, -16.0, Vector3(26.0, 18.0, 16.0)],
		["res://assets/models/tevy/warehouse.glb", 520.0, -3280.0, 10.0, Vector3(30.0, 10.0, 24.0)],
		["res://assets/models/tevy/cooling-tower.glb", 1880.0, 420.0, 0.0, Vector3(22.0, 36.0, 22.0)],
		["res://assets/models/tevy/grain-silos.glb", -1720.0, 1860.0, 12.0, Vector3(18.0, 16.0, 14.0)],
		["res://assets/models/tevy/boiler-room.glb", 1640.0, -2140.0, 22.0, Vector3(16.0, 9.0, 12.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -1540.0, -2460.0, 26.0, Vector3(22.0, 13.0, 16.0)],
		["res://assets/models/tevy/workshop-building.glb", 920.0, 2680.0, -8.0, Vector3(16.0, 8.0, 14.0)],
		["res://assets/models/tevy/concrete-frame-build.glb", -880.0, 2460.0, 30.0, Vector3(16.0, 12.0, 14.0)],
	]
	for mark in marks:
		var x := float(mark[1])
		var z := float(mark[2])
		if host._island_height(x, z) < 72.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-large.glb", x + 16.0, z - 10.0, 1.1, 20.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 14.0, z + 12.0, 1.3, 36.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x + 10.0, z + 14.0, 1.2, 18.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	for i in 180:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(10.2, 26.0)
		var z := rng.randf_range(-500.0, 36.0)
		if absf(x) < 7.2 and z > -560.0 and z < 52.0:
			continue
		var path := "res://assets/models/tevy/dead-thornbush.glb"
		match i % 5:
			1:
				path = "res://assets/models/tevy/dead-branches.glb"
			2:
				path = "res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf"
			3:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			4:
				path = "res://assets/models/tevy/dead-spruce.glb"
		_drop(path, x, z, rng.randf_range(0.9, 1.45), rng.randf_range(0.0, 360.0))

func _plateau_sprawl() -> void:
	var quarters := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", -54.0, -28.0, 22.0, Vector3(18.0, 11.0, 14.0)],
		["res://assets/models/tevy/apartment-block.glb", 62.0, -52.0, -18.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/school-building.glb", -118.0, -92.0, 16.0, Vector3(22.0, 10.0, 16.0)],
		["res://assets/models/tevy/factory-hall.glb", 124.0, 42.0, -8.0, Vector3(22.0, 10.0, 28.0)],
		["res://assets/models/tevy/warehouse.glb", -148.0, 64.0, 12.0, Vector3(24.0, 9.0, 20.0)],
		["res://assets/models/tevy/boiler-room.glb", 92.0, 108.0, 28.0, Vector3(14.0, 8.0, 11.0)],
		["res://assets/models/tevy/public-housing-slab.glb", -168.0, -160.0, -14.0, Vector3(24.0, 14.0, 12.0)],
		["res://assets/models/tevy/hospital-building.glb", 188.0, -168.0, 8.0, Vector3(28.0, 16.0, 20.0)],
		["res://assets/models/tevy/concrete-frame-build.glb", -42.0, -210.0, 20.0, Vector3(14.0, 11.0, 12.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", 46.0, -188.0, -22.0, Vector3(18.0, 12.0, 12.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", -210.0, 140.0, 34.0, Vector3(12.0, 7.0, 10.0)],
		["res://assets/models/tevy/workshop-building.glb", 230.0, 96.0, -16.0, Vector3(15.0, 7.0, 13.0)],
		["res://assets/models/tevy/grain-silos.glb", -260.0, -40.0, 10.0, Vector3(14.0, 14.0, 10.0)],
		["res://assets/models/tevy/cooling-tower.glb", 280.0, -280.0, 0.0, Vector3(22.0, 34.0, 22.0)],
		["res://assets/models/tevy/apartment-block.glb", -320.0, 220.0, 18.0, Vector3(22.0, 15.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", 340.0, 180.0, 6.0, Vector3(24.0, 11.0, 30.0)],
		["res://assets/models/tevy/school-building.glb", -380.0, -320.0, -10.0, Vector3(22.0, 10.0, 16.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 410.0, 260.0, 24.0, Vector3(18.0, 11.0, 14.0)],
		["res://assets/models/tevy/warehouse.glb", -460.0, 40.0, 14.0, Vector3(24.0, 9.0, 20.0)],
		["res://assets/models/tevy/hospital-building.glb", 490.0, -120.0, -8.0, Vector3(26.0, 15.0, 18.0)],
		["res://assets/models/tevy/public-housing-slab.glb", -80.0, 280.0, 12.0, Vector3(22.0, 13.0, 12.0)],
		["res://assets/models/tevy/boiler-room.glb", 70.0, 260.0, -20.0, Vector3(14.0, 8.0, 11.0)],
		["res://assets/models/tevy/apartment-block.glb", 140.0, -420.0, 16.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", -160.0, -480.0, 8.0, Vector3(22.0, 10.0, 28.0)],
	]
	for mark in quarters:
		var x := float(mark[1])
		var z := float(mark[2])
		if absf(x) < 16.0 and z > -120.0 and z < 60.0:
			continue
		if host._island_height(x, z) < 74.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-large.glb", x + 12.0, z - 9.0, 1.15, 24.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 14.0, z + 10.0, 1.3, 40.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 15.0, z + 13.0, 1.15, 66.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x - 9.0, z - 12.0, 1.25, 18.0)
		_drop("res://assets/models/tevy/wrecked-sedan.glb", x + 8.0, z + 16.0, 1.0, 50.0)
	var start_mass := [
		["res://assets/models/tevy/wrecked-bus.glb", -16.5, 30.0, 1.0, 78.0],
		["res://assets/models/tevy/rubble-heap-large.glb", -14.2, 24.5, 1.2, 20.0],
		["res://assets/models/tevy/burnt-truck-cab.glb", 15.8, 20.0, 1.05, 120.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", 14.6, 26.5, 1.15, 40.0],
		["res://assets/models/tevy/fallen-log.glb", -13.8, 18.0, 1.2, 64.0],
		["res://assets/models/tevy/dead-spruce.glb", 17.4, 12.0, 1.35, 16.0],
		["res://assets/models/tevy/spooky-tree.glb", -18.2, 10.0, 1.25, 50.0],
		["res://assets/props/ph/concrete_road_barrier/concrete_road_barrier_1k.gltf", 13.2, 16.4, 1.0, 12.0],
		["res://assets/props/ph/Barrel_02/Barrel_02_1k.gltf", -12.6, 33.5, 1.0, 8.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", -20.5, 22.0, 1.0, 80.0],
		["res://assets/models/tevy/rubble-heap-large.glb", 18.5, 4.0, 1.25, 30.0],
		["res://assets/models/tevy/dead-thornbush.glb", -15.4, 6.0, 1.4, 22.0],
	]
	for bit in start_mass:
		_drop(str(bit[0]), float(bit[1]), float(bit[2]), float(bit[3]), float(bit[4]))
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-28.0, 0.0, -8.0), 70.0, Vector3(18.0, 12.0, 14.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(34.0, 0.0, -18.0), -24.0, Vector3(14.0, 8.5, 11.0))
	var rocks := [
		["res://assets/props/ph/rock_face_01/rock_face_01_1k.gltf", -28.0, 8.0, 0.72, 30.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", 32.0, -24.0, 0.64, 110.0],
		["res://assets/models/tevy/rock-outcrop.glb", -36.0, -70.0, 0.9, 18.0],
		["res://assets/props/ph/rock_face_01/rock_face_01_1k.gltf", 48.0, -140.0, 0.8, 70.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", -70.0, -150.0, 0.7, 140.0],
		["res://assets/models/tevy/rock-outcrop.glb", 24.0, 70.0, 0.85, 44.0],
		["res://assets/props/ph/rock_face_01/rock_face_01_1k.gltf", 500.0, -8.0, 0.9, 20.0],
		["res://assets/props/ph/rock_face_02/rock_face_02_1k.gltf", 556.0, -78.0, 0.82, 160.0],
		["res://assets/models/tevy/rock-outcrop.glb", 486.0, -70.0, 1.0, 80.0],
	]
	for rock in rocks:
		_drop(str(rock[0]), float(rock[1]), float(rock[2]), float(rock[3]), float(rock[4]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 441
	for i in 260:
		var x := rng.randf_range(-520.0, 520.0)
		var z := rng.randf_range(-640.0, 360.0)
		if absf(x) < 11.0 and z > -140.0 and z < 58.0:
			continue
		if host._island_height(x, z) < 74.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 7:
			1:
				path = "res://assets/models/tevy/spooky-tree.glb"
			2:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			3:
				path = "res://assets/props/ph/dead_tree_trunk_02/dead_tree_trunk_02_1k.gltf"
			4:
				path = "res://assets/models/tevy/fallen-log.glb"
			5:
				path = "res://assets/props/ph/rock_07/rock_07_1k.gltf"
			6:
				path = "res://assets/models/tevy/rubble-heap-medium.glb"
		_drop(path, x, z, rng.randf_range(0.95, 1.55), rng.randf_range(0.0, 360.0))
	_near_ruin_frame()
	_outer_quarters()

func _near_ruin_frame() -> void:
	_place_weathered("res://assets/models/tevy/ruined-apartment-shell.glb", Vector3(-36.0, 0.0, 8.0), 62.0, Vector3(18.0, 12.0, 14.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(30.0, 0.0, -4.0), -28.0, Vector3(20.0, 10.0, 26.0))
	_place_weathered("res://assets/models/tevy/boiler-room.glb", Vector3(-24.0, 0.0, 16.0), 48.0, Vector3(14.0, 9.0, 11.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(-48.0, 0.0, -46.0), 14.0, Vector3(22.0, 10.0, 16.0))
	_place_weathered("res://assets/models/tevy/warehouse.glb", Vector3(52.0, 0.0, -62.0), -8.0, Vector3(22.0, 9.0, 18.0))
	var near := [
		["res://assets/models/tevy/cliff-face.glb", -68.0, 52.0, 0.42, 20.0],
		["res://assets/models/tevy/cliff-face.glb", 74.0, -28.0, 0.4, 140.0],
		["res://assets/props/ph/modular_electric_cables/modular_electric_cables_1k.gltf", -18.0, 14.0, 1.0, 8.0],
		["res://assets/props/ph/modular_electric_cables/modular_electric_cables_1k.gltf", 20.0, -36.0, 1.0, 96.0],
		["res://assets/models/tevy/steel-drum.glb", -12.4, 36.5, 1.0, 20.0],
		["res://assets/props/ph/oil_tin/oil_tin_1k.gltf", 11.6, 33.2, 1.0, 40.0],
		["res://assets/props/ph/oil_tin/oil_tin_1k.gltf", -11.2, 21.0, 1.15, 70.0],
		["res://assets/props/ph/Barrel_01/Barrel_01_1k.gltf", 12.8, 38.4, 1.0, 12.0],
		["res://assets/props/ph/old_tyre/old_tyre_1k.gltf", -13.6, 40.2, 1.0, 28.0],
		["res://assets/props/ph/concrete_road_barrier_02/concrete_road_barrier_02_1k.gltf", 14.4, 8.5, 1.0, 78.0],
		["res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf", -19.5, 28.0, 1.2, 34.0],
		["res://assets/props/ph/tree_stump_01/tree_stump_01_1k.gltf", 16.2, 30.5, 1.3, 10.0],
		["res://assets/props/ph/dry_branches_medium_01/dry_branches_medium_01_1k.gltf", -14.8, 14.5, 1.2, 50.0],
		["res://assets/models/tevy/dead-thornbush.glb", 15.5, 22.0, 1.35, 16.0],
		["res://assets/models/tevy/rock-outcrop.glb", -17.2, 2.0, 1.1, 44.0],
		["res://assets/models/tevy/wrecked-sedan.glb", 19.5, 34.0, 1.0, 110.0],
		["res://assets/models/tevy/rubble-heap-large.glb", -21.0, 36.0, 1.2, 8.0],
		["res://assets/models/tevy/dead-thornbush.glb", 18.8, 16.0, 1.45, 60.0],
		["res://assets/models/tevy/spooky-tree.glb", -24.0, 18.0, 1.35, 24.0],
		["res://assets/models/tevy/dead-spruce.glb", 26.0, 26.0, 1.4, 80.0],
		["res://assets/models/tevy/fallen-log.glb", 13.4, 44.0, 1.15, 18.0],
		["res://assets/props/ph/modular_chainlink_fence/modular_chainlink_fence_1k.gltf", -16.8, 8.0, 1.0, 70.0],
	]
	for bit in near:
		_drop(str(bit[0]), float(bit[1]), float(bit[2]), float(bit[3]), float(bit[4]))
	_drop("res://assets/models/tevy/wrecked-bus.glb", -28.0, 22.0, 1.0, 70.0)
	_drop("res://assets/models/tevy/burnt-truck-cab.glb", 27.0, 18.0, 1.0, 108.0)
	_drop("res://assets/models/tevy/rubble-heap-large.glb", -24.0, 8.0, 1.15, 16.0)
	_drop("res://assets/models/tevy/rubble-heap-medium.glb", 25.0, -8.0, 1.1, 40.0)
	_drop("res://assets/models/tevy/scrap-wall-straight.glb", -22.0, -6.0, 1.0, 82.0)
	_drop("res://assets/models/tevy/dead-spruce.glb", -30.0, 12.0, 1.25, 14.0)
	_drop("res://assets/models/tevy/spooky-tree.glb", 29.0, 4.0, 1.2, 48.0)
	_drop("res://assets/models/tevy/fallen-log.glb", -26.0, 34.0, 1.1, 22.0)
	_drop("res://assets/models/airfield/rust_container.glb", 28.0, 32.0, 1.0, 16.0)
	_drop("res://assets/models/tevy/steel-drum.glb", -18.0, 40.0, 1.0, 8.0)

func _outer_quarters() -> void:
	var quarters := [
		["res://assets/models/tevy/apartment-block.glb", -720.0, 240.0, 12.0, Vector3(22.0, 15.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", 760.0, -80.0, -10.0, Vector3(24.0, 11.0, 30.0)],
		["res://assets/models/tevy/hospital-building.glb", -640.0, -720.0, 8.0, Vector3(26.0, 15.0, 18.0)],
		["res://assets/models/tevy/school-building.glb", 680.0, 420.0, 16.0, Vector3(22.0, 10.0, 16.0)],
		["res://assets/models/tevy/warehouse.glb", -860.0, -180.0, 6.0, Vector3(24.0, 9.0, 20.0)],
		["res://assets/models/tevy/boiler-room.glb", 820.0, 760.0, -14.0, Vector3(14.0, 8.0, 11.0)],
		["res://assets/models/tevy/public-housing-slab.glb", -540.0, 980.0, 18.0, Vector3(22.0, 13.0, 12.0)],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 540.0, -980.0, 20.0, Vector3(18.0, 11.0, 14.0)],
		["res://assets/models/tevy/cooling-tower.glb", -980.0, 640.0, 0.0, Vector3(22.0, 34.0, 22.0)],
		["res://assets/models/tevy/grain-silos.glb", 980.0, -420.0, 8.0, Vector3(14.0, 14.0, 10.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", -300.0, 1180.0, -12.0, Vector3(18.0, 12.0, 12.0)],
		["res://assets/models/tevy/workshop-building.glb", 360.0, 1120.0, 10.0, Vector3(15.0, 7.0, 13.0)],
		["res://assets/models/tevy/apartment-block.glb", 1120.0, 260.0, 14.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", -1180.0, -360.0, 6.0, Vector3(22.0, 10.0, 28.0)],
		["res://assets/models/tevy/hospital-building.glb", 240.0, -1480.0, -6.0, Vector3(26.0, 15.0, 18.0)],
		["res://assets/models/tevy/school-building.glb", -200.0, 1420.0, 12.0, Vector3(22.0, 10.0, 16.0)],
	]
	for mark in quarters:
		var x := float(mark[1])
		var z := float(mark[2])
		if host._island_height(x, z) < 74.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-large.glb", x + 14.0, z - 10.0, 1.2, 18.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 16.0, z + 12.0, 1.35, 30.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 17.0, z + 14.0, 1.2, 70.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x - 11.0, z - 13.0, 1.3, 22.0)
		_drop("res://assets/props/ph/dead_tree_trunk_02/dead_tree_trunk_02_1k.gltf", x + 9.0, z + 18.0, 1.15, 48.0)
		_drop("res://assets/models/tevy/cliff-face.glb", x - 22.0, z - 18.0, 0.62, 24.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 902
	for i in 220:
		var x := rng.randf_range(-1200.0, 1200.0)
		var z := rng.randf_range(-1500.0, 1300.0)
		if absf(x) < 80.0 and z > -200.0 and z < 80.0:
			continue
		if host._island_height(x, z) < 74.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 6:
			1:
				path = "res://assets/models/tevy/spooky-tree.glb"
			2:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			3:
				path = "res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf"
			4:
				path = "res://assets/models/tevy/fallen-log.glb"
			5:
				path = "res://assets/props/ph/rock_09/rock_09_1k.gltf"
		_drop(path, x, z, rng.randf_range(1.0, 1.6), rng.randf_range(0.0, 360.0))

func _ash_yards() -> void:
	var yards := [
		["res://assets/models/tevy/ruined-apartment-shell.glb", -64.0, 48.0, 18.0, Vector3(18.0, 11.0, 14.0)],
		["res://assets/models/tevy/factory-hall.glb", 74.0, 72.0, -16.0, Vector3(22.0, 10.0, 28.0)],
		["res://assets/models/tevy/school-building.glb", -92.0, -118.0, 12.0, Vector3(22.0, 10.0, 16.0)],
		["res://assets/models/tevy/boiler-room.glb", 108.0, -96.0, -22.0, Vector3(14.0, 8.0, 11.0)],
		["res://assets/models/tevy/warehouse.glb", -132.0, 118.0, 8.0, Vector3(24.0, 9.0, 20.0)],
		["res://assets/models/tevy/hospital-building.glb", 156.0, 142.0, -8.0, Vector3(28.0, 16.0, 20.0)],
		["res://assets/models/tevy/public-housing-slab.glb", -188.0, -188.0, 16.0, Vector3(22.0, 13.0, 12.0)],
		["res://assets/models/tevy/grain-silos.glb", 198.0, -188.0, 10.0, Vector3(14.0, 14.0, 10.0)],
		["res://assets/models/tevy/workshop-building.glb", -214.0, 168.0, -14.0, Vector3(15.0, 7.0, 13.0)],
		["res://assets/models/tevy/apartment-block.glb", 228.0, 188.0, 12.0, Vector3(20.0, 14.0, 14.0)],
		["res://assets/models/tevy/concrete-frame-build.glb", -48.0, -168.0, 24.0, Vector3(14.0, 11.0, 12.0)],
		["res://assets/models/tevy/mixed-tenant-block.glb", 52.0, 196.0, -18.0, Vector3(18.0, 12.0, 12.0)],
	]
	for mark in yards:
		var x := float(mark[1])
		var z := float(mark[2])
		if absf(x) < 16.0 and z > -40.0 and z < 36.0:
			continue
		if host._island_height(x, z) < 74.0:
			continue
		_place_weathered(str(mark[0]), Vector3(x, 0.0, z), float(mark[3]), mark[4])
		_drop("res://assets/models/tevy/rubble-heap-medium.glb", x + 10.0, z - 8.0, 1.1, 18.0)
		_drop("res://assets/models/tevy/dead-spruce.glb", x - 12.0, z + 9.0, 1.25, 36.0)
		_drop("res://assets/models/tevy/spooky-tree.glb", x + 13.0, z + 11.0, 1.15, 72.0)
		_drop("res://assets/models/tevy/dead-thornbush.glb", x - 8.0, z - 10.0, 1.2, 14.0)
		_drop("res://assets/props/boulder/boulder_01_1k.gltf", x + 7.0, z + 6.0, 1.4, 28.0)
		_drop("res://assets/models/tevy/fallen-log.glb", x - 9.0, z + 4.0, 1.05, 60.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1204
	for i in 90:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(18.0, 78.0)
		var z := rng.randf_range(-280.0, 90.0)
		if host._island_height(x, z) < 74.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 5:
			1:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			2:
				path = "res://assets/models/tevy/spooky-tree.glb"
			3:
				path = "res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf"
			4:
				path = "res://assets/props/boulder/boulder_01_1k.gltf"
		_drop(path, x, z, rng.randf_range(1.05, 1.55), rng.randf_range(0.0, 360.0))

func _basin_rim_fill() -> void:
	var rim := [
		["res://assets/models/tevy/rubble-heap-large.glb", 492.0, -22.0, 1.35, 20.0],
		["res://assets/models/tevy/rubble-heap-medium.glb", 498.0, -54.0, 1.2, 70.0],
		["res://assets/models/tevy/dead-spruce.glb", 484.0, -18.0, 1.35, 12.0],
		["res://assets/models/tevy/dead-spruce.glb", 478.0, -48.0, 1.25, 40.0],
		["res://assets/models/tevy/spooky-tree.glb", 502.0, -8.0, 1.2, 80.0],
		["res://assets/models/tevy/fallen-log.glb", 488.0, -34.0, 1.15, 24.0],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 560.0, -92.0, 1.0, 18.0],
		["res://assets/models/tevy/housing-facade-window.glb", 548.0, 8.0, 1.0, -12.0],
		["res://assets/models/airfield/factory_facade_ruin.glb", 572.0, -18.0, 1.0, 8.0],
		["res://assets/props/boulder/boulder_01_1k.gltf", 496.0, -40.0, 1.5, 30.0],
		["res://assets/models/tevy/wrecked-sedan.glb", 474.0, -62.0, 1.0, 50.0],
		["res://assets/models/tevy/steam-pipe-run.glb", 540.0, -78.0, 1.0, 16.0],
	]
	for bit in rim:
		_drop(str(bit[0]), float(bit[1]), float(bit[2]), float(bit[3]), float(bit[4]))
	_radiation_sign(Vector3(486.0, host._island_height(486.0, -26.0), -26.0), 70.0)
	_radiation_sign(Vector3(490.0, host._island_height(490.0, -52.0), -52.0), 110.0)

func _plateau_ruin_fill() -> void:
	_place_weathered("res://assets/models/tevy/cooling-tower.glb", Vector3(128.0, 0.0, -52.0), 0.0, Vector3(36.0, 48.0, 36.0))
	_place_weathered("res://assets/models/tevy/factory-hall.glb", Vector3(96.0, 0.0, -18.0), -12.0, Vector3(22.0, 10.0, 28.0))
	_place_weathered("res://assets/models/tevy/public-housing-slab.glb", Vector3(-92.0, 0.0, 58.0), 14.0, Vector3(22.0, 13.0, 12.0))
	_place_weathered("res://assets/models/tevy/hospital-building.glb", Vector3(148.0, 0.0, 48.0), -8.0, Vector3(28.0, 16.0, 20.0))
	_place_weathered("res://assets/models/tevy/grain-silos.glb", Vector3(-118.0, 0.0, -78.0), 10.0, Vector3(14.0, 14.0, 10.0))
	_place_weathered("res://assets/models/tevy/school-building.glb", Vector3(86.0, 0.0, 104.0), -16.0, Vector3(22.0, 10.0, 16.0))
	_place_weathered("res://assets/models/tevy/primary-crusher.glb", Vector3(-148.0, 0.0, 24.0), 18.0, Vector3(16.0, 10.0, 14.0))
	_place_weathered("res://assets/models/tevy/apartment-block.glb", Vector3(-74.0, 0.0, 118.0), 12.0, Vector3(20.0, 14.0, 14.0))
	_place("res://assets/models/tevy/railway-viaduct-span.glb", Vector3(72.0, 0.0, -138.0), -8.0, Vector3(18.0, 8.0, 8.0))
	_place("res://assets/models/tevy/steam-stack.glb", Vector3(-92.0, 0.0, 8.0), 8.0, Vector3(6.4, 13.0, 6.4))
	var marks := [
		["res://assets/models/tevy/rubble-heap-large.glb", -16.5, 22.0, 1.2, 28.0],
		["res://assets/models/tevy/rubble-heap-large.glb", 17.4, 16.0, 1.15, 70.0],
		["res://assets/models/tevy/rubble-pile-set.glb", -18.2, 8.0, 1.05, 40.0],
		["res://assets/models/tevy/wrecked-pickup.glb", 20.5, 6.0, 1.0, 112.0],
		["res://assets/models/tevy/fuel-truck.glb", -22.0, -8.0, 1.0, 64.0],
		["res://assets/models/tevy/steam-pipe-run.glb", 18.6, 28.0, 1.0, 96.0],
		["res://assets/models/airfield/factory_facade_ruin.glb", -32.0, 4.0, 1.0, 78.0],
		["res://assets/models/tevy/ruined-apartment-shell.glb", 38.0, 22.0, 1.0, -18.0],
		["res://assets/models/tevy/concrete-frame-build.glb", -40.0, 34.0, 1.0, 24.0],
		["res://assets/models/airfield/rust_container.glb", 22.0, 32.0, 1.0, 18.0],
		["res://assets/models/airfield/rust_container.glb", -24.0, 30.0, 1.0, -12.0],
		["res://assets/models/tevy/dead-spruce.glb", -14.5, 12.0, 1.45, 20.0],
		["res://assets/models/tevy/dead-spruce.glb", 15.2, 4.0, 1.35, 48.0],
		["res://assets/models/tevy/spooky-tree.glb", -26.0, 40.0, 1.3, 16.0],
		["res://assets/models/tevy/spooky-tree.glb", 28.0, -12.0, 1.25, 80.0],
		["res://assets/models/tevy/dead-thornbush.glb", -13.2, 26.0, 1.4, 8.0],
		["res://assets/models/tevy/dead-thornbush.glb", 14.6, 20.0, 1.35, 36.0],
		["res://assets/models/tevy/fallen-log.glb", -15.4, 34.0, 1.1, 84.0],
		["res://assets/models/tevy/fallen-log.glb", 16.8, 38.0, 1.05, 12.0],
		["res://assets/models/tevy/scrap-wall-straight.glb", -30.0, 16.0, 1.0, 70.0],
		["res://assets/models/tevy/derelict-railcar.glb", 64.0, -156.0, 1.0, 8.0],
		["res://assets/models/tevy/covered-freight-wagon.glb", 74.0, -170.0, 1.0, 12.0],
		["res://assets/models/tevy/housing-facade-window.glb", 512.0, -8.0, 1.15, 20.0],
		["res://assets/models/tevy/rubble-heap-large.glb", 508.0, -62.0, 1.3, 40.0],
		["res://assets/models/tevy/wrecked-bus.glb", 548.0, -48.0, 1.0, 70.0],
		["res://assets/models/tevy/dead-spruce.glb", 506.0, -12.0, 1.4, 24.0],
		["res://assets/models/tevy/cliff-face.glb", 470.0, -36.0, 0.55, 90.0],
	]
	for bit in marks:
		_drop(str(bit[0]), float(bit[1]), float(bit[2]), float(bit[3]), float(bit[4]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 70:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(12.5, 46.0)
		var z := rng.randf_range(-70.0, 48.0)
		if host._island_height(x, z) < 74.0:
			continue
		var path := "res://assets/models/tevy/dead-spruce.glb"
		match i % 6:
			1:
				path = "res://assets/models/tevy/spooky-tree.glb"
			2:
				path = "res://assets/models/tevy/dead-thornbush.glb"
			3:
				path = "res://assets/models/tevy/fallen-log.glb"
			4:
				path = "res://assets/models/tevy/rubble-heap-medium.glb"
			5:
				path = "res://assets/props/ph/dead_tree_trunk/dead_tree_trunk_1k.gltf"
		_drop(path, x, z, rng.randf_range(1.05, 1.5), rng.randf_range(0.0, 360.0))
	_radiation_sign(Vector3(48.0, host._island_height(48.0, -58.0), -58.0), 40.0)
	_radiation_sign(Vector3(-56.0, host._island_height(-56.0, -110.0), -110.0), 120.0)

