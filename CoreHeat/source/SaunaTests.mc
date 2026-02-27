using Toybox.Test;

(:test)
function testSessionPhaseFlow(logger) {
    var model = new SaunaModel();
    model.setFirstPhase(0);
    model.startSession();

    var state = model.getUiState();
    Test.assertEqual(true, state[:sessionActive]);
    Test.assertEqual(0, state[:pageIndex]);
    Test.assertEqual("Warming", state[:phaseLabel]);
    Test.assertEqual(1, state[:warmCycles]);
    Test.assertEqual(0, state[:coolCycles]);

    model.togglePhase();
    state = model.getUiState();
    Test.assertEqual("Cooling", state[:phaseLabel]);
    Test.assertEqual(1, state[:warmCycles]);
    Test.assertEqual(1, state[:coolCycles]);

    model.nextPage();
    state = model.getUiState();
    Test.assertEqual(1, state[:pageIndex]);

    model.prevPage();
    state = model.getUiState();
    Test.assertEqual(0, state[:pageIndex]);

    model.stopSession();
    state = model.getUiState();
    Test.assertEqual(false, state[:sessionActive]);

    return true;
}

(:test)
function testPhaseAlarmPerPhase(logger) {
    var model = new SaunaModel();
    model.setSoundsEnabled(false);
    model.setVibrationsEnabled(false);
    model.setTimeAlarmMin(5);
    model.setFirstPhase(0);

    model.startSession();
    model.setPhaseElapsedForTest(301);
    model.onTick();
    Test.assertEqual(true, model.didCurrentPhaseAlarmTrigger());

    model.togglePhase();
    Test.assertEqual(false, model.didCurrentPhaseAlarmTrigger());

    model.setPhaseElapsedForTest(301);
    model.onTick();
    Test.assertEqual(true, model.didCurrentPhaseAlarmTrigger());

    model.stopSession();

    return true;
}

(:test)
function testSettingsPersistence(logger) {
    var model = new SaunaModel();
    model.setTimeAlarmMin(15);
    model.setSoundsEnabled(false);
    model.setVibrationsEnabled(true);
    model.setFirstPhase(1);
    model.setFitFileMode(1);

    var model2 = new SaunaModel();
    model2.reloadSettings();

    Test.assertEqual(15, model2.getTimeAlarmMin());
    Test.assertEqual(false, model2.getSoundsEnabled());
    Test.assertEqual(true, model2.getVibrationsEnabled());
    Test.assertEqual(1, model2.getFirstPhase());
    Test.assertEqual(1, model2.getFitFileMode());

    // Restore defaults for normal app usage after tests.
    model2.setTimeAlarmMin(10);
    model2.setSoundsEnabled(true);
    model2.setVibrationsEnabled(true);
    model2.setFirstPhase(0);
    model2.setFitFileMode(0);

    return true;
}
