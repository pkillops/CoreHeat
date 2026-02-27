using Toybox.Application as App;
using Toybox.Application.Storage as Storage;
using Toybox.Activity as Activity;
using Toybox.ActivityMonitor;
using Toybox.ActivityRecording;
using Toybox.Attention;
using Toybox.Sensor;
using Toybox.System;
using Toybox.UserProfile;

class SaunaModel {
    const SESSION_NAME = "Sauna Pro";

    const PHASE_WARMING = 0;
    const PHASE_COOLING = 1;

    const PAGE_COUNT = 5;

    const FIT_MODE_RECOMMENDED = 0;
    const FIT_MODE_HEALTH_MONITORING = 1;

    const STORAGE_KEY_LAST_SUMMARY = "lastSummary";
    const STORAGE_KEY_SESSION_COUNT = "savedSessionCount";

    const STORAGE_KEY_TIME_ALARM_MIN = "timeAlarmMin";
    const STORAGE_KEY_SOUNDS_ENABLED = "soundsEnabled";
    const STORAGE_KEY_VIBRATIONS_ENABLED = "vibrationsEnabled";
    const STORAGE_KEY_FIRST_PHASE = "firstPhase";
    const STORAGE_KEY_FIT_FILE_MODE = "fitFileMode";

    const DEFAULT_TIME_ALARM_MIN = 10;
    const DEFAULT_SOUNDS_ENABLED = true;
    const DEFAULT_VIBRATIONS_ENABLED = true;
    const DEFAULT_FIRST_PHASE = PHASE_WARMING;
    const DEFAULT_FIT_FILE_MODE = FIT_MODE_RECOMMENDED;
    const DEFAULT_TEMP_C = 80.0;

    const MAX_SAFE_TEMP_C = 45.0;

    var mSessionActive = false;
    var mSessionStartMs = null;
    var mSessionEndMs = null;
    var mPhaseStartMs = null;
    var mCurrentPhase = PHASE_WARMING;

    var mWarmCycles = 0;
    var mCoolCycles = 0;
    var mTotalWarmSec = 0;
    var mTotalCoolSec = 0;

    var mFitSession = null;

    var mFirstPhase = DEFAULT_FIRST_PHASE;
    var mFitFileMode = DEFAULT_FIT_FILE_MODE;
    var mTimeAlarmMin = DEFAULT_TIME_ALARM_MIN;
    var mSoundsEnabled = DEFAULT_SOUNDS_ENABLED;
    var mVibrationsEnabled = DEFAULT_VIBRATIONS_ENABLED;

    var mCurrentPageIndex = 0;

    var mStepsBaseline = 0;
    var mCaloriesBaseline = 0.0;

    var mLastSummary = null;
    var mSavedSessionCount = 0;
    var mLastFitSaveSuccess = false;
    var mLastLocalSaveSuccess = false;

    var mCurrentTempC = null;
    var mHasTemperature = false;
    
    var mAlarmTriggeredForCurrentPhase = false;
    var mOverheatTriggered = false;

    function initialize() {
        reloadSettings();
    }

    function reloadSettings() {
        mTimeAlarmMin = getStoredNumber(STORAGE_KEY_TIME_ALARM_MIN, DEFAULT_TIME_ALARM_MIN);
        mSoundsEnabled = getStoredBoolean(STORAGE_KEY_SOUNDS_ENABLED, DEFAULT_SOUNDS_ENABLED);
        mVibrationsEnabled = getStoredBoolean(STORAGE_KEY_VIBRATIONS_ENABLED, DEFAULT_VIBRATIONS_ENABLED);
        mFirstPhase = getStoredNumber(STORAGE_KEY_FIRST_PHASE, DEFAULT_FIRST_PHASE);
        mFitFileMode = getStoredNumber(STORAGE_KEY_FIT_FILE_MODE, DEFAULT_FIT_FILE_MODE);
        mSavedSessionCount = getStoredNumber(STORAGE_KEY_SESSION_COUNT, 0);
    }

    function startSession() {
        if (mSessionActive) { return; }
        
        mSessionActive = true;
        mSessionStartMs = System.getTimer();
        mSessionEndMs = null;
        
        mPhaseStartMs = mSessionStartMs;
        mCurrentPhase = mFirstPhase;
        
        mWarmCycles = (mCurrentPhase == PHASE_WARMING) ? 1 : 0;
        mCoolCycles = (mCurrentPhase == PHASE_COOLING) ? 1 : 0;
        mTotalWarmSec = 0;
        mTotalCoolSec = 0;
        mAlarmTriggeredForCurrentPhase = false;
        mOverheatTriggered = false;
        
        captureBaselines();
        enableSensors();
        startFitRecording();
    }

    function stopSession() {
        if (!mSessionActive) { return; }
        
        mSessionActive = false;
        mSessionEndMs = System.getTimer();
        
        commitCurrentPhaseTime();
        
        stopFitRecording();
        disableSensors();
        
        saveSummary(getSummary());
        mSavedSessionCount += 1;
        Storage.setValue(STORAGE_KEY_SESSION_COUNT, mSavedSessionCount);
    }

    function discardSession() {
        if (!mSessionActive) { return; }
        
        mSessionActive = false;
        mSessionEndMs = System.getTimer();
        
        if (mFitSession != null) {
            try {
                mFitSession.stop();
                mFitSession.discard();
            } catch(e) {}
            mFitSession = null;
        }
        
        disableSensors();
    }

    // ... inside onTick ...
    function onTick() {
        refreshTemperature();
        maybeTriggerPhaseAlert();
        checkOverheat();
    }

    function checkOverheat() {
        if (!mSessionActive) { return; }
        
        if (mHasTemperature && mCurrentTempC > MAX_SAFE_TEMP_C) {
            // Only trigger once per session or throttle it? 
            // Better to trigger periodically if it stays high, but let's just trigger once every 30s or so?
            // For now, let's trigger and set a flag, but we might want to remind them.
            // Let's rely on standard throttle or just simple "if > 45 trigger".
            // To avoid spamming, let's use a specialized alert pattern or interval.
            // For simplicity in this pass: Trigger if high and not recently triggered?
            
            // Actually, let's just piggyback on the alert system.
            if (!mOverheatTriggered) {
               triggerOverheatAlert();
               mOverheatTriggered = true; 
            }
        } else {
            mOverheatTriggered = false; // Reset if temp drops
        }
    }

    function triggerOverheatAlert() {
        if (Toybox has :Attention) {
             if (Attention has :playTone && Attention has :TONE_LOUD_BEEP) {
                try { Attention.playTone(Attention.TONE_LOUD_BEEP); } catch(e) {}
             }
             if (Attention has :vibrate && Attention has :VibeProfile) {
                try {
                    Attention.vibrate([
                        new Attention.VibeProfile(100, 1000), 
                        new Attention.VibeProfile(0, 100), 
                        new Attention.VibeProfile(100, 1000)
                    ]);
                } catch(e) {}
             }
        }
    }

    function togglePhase() {
        if (!mSessionActive) {
            return;
        }

        commitCurrentPhaseTime();

        if (mCurrentPhase == PHASE_WARMING) {
            mCurrentPhase = PHASE_COOLING;
            mCoolCycles += 1;
        } else {
            mCurrentPhase = PHASE_WARMING;
            mWarmCycles += 1;
        }

        mPhaseStartMs = System.getTimer();
        mAlarmTriggeredForCurrentPhase = false;

        if (mFitSession != null) {
            try {
                mFitSession.addLap();
            } catch (e) {
            }
        }
    }

    function nextPage() {
        mCurrentPageIndex = (mCurrentPageIndex + 1) % PAGE_COUNT;
    }

    function prevPage() {
        mCurrentPageIndex -= 1;
        if (mCurrentPageIndex < 0) {
            mCurrentPageIndex = PAGE_COUNT - 1;
        }
    }

    function openSettings() {
        return true;
    }

    function isSessionActive() {
        return mSessionActive;
    }

    function getElapsedSeconds() {
        if (mSessionStartMs == null) {
            return 0;
        }

        var endMs = mSessionEndMs;
        if (mSessionActive) {
            endMs = System.getTimer();
        }

        return ((endMs - mSessionStartMs) / 1000).toNumber();
    }

    function getPhaseElapsedSeconds() {
        if (mPhaseStartMs == null) {
            return 0;
        }

        var endMs = mSessionEndMs;
        if (mSessionActive) {
            endMs = System.getTimer();
        }

        return ((endMs - mPhaseStartMs) / 1000).toNumber();
    }

    function getUiState() {
        var activityInfo = getActivityInfoSafe();
        var dayInfo = getActivityMonitorInfoSafe();
        var sensorInfo = getSensorInfoSafe();
        var stats = System.getSystemStats();

        var heartRate = getHeartRate(activityInfo, sensorInfo);
        var hrZone = getHeartRateZone(heartRate);

        var temperature = null;
        if (sensorInfo != null) {
            temperature = sensorInfo.temperature;
        }

        if (temperature instanceof Number || temperature instanceof Float) {
            mCurrentTempC = temperature.toFloat();
            mHasTemperature = true;
        }

        var sessionSteps = null;
        var daySteps = null;
        if (dayInfo != null && dayInfo.steps != null) {
            daySteps = dayInfo.steps;
            sessionSteps = (dayInfo.steps - mStepsBaseline);
            if (sessionSteps < 0) {
                sessionSteps = 0;
            }
        }

        var sessionCalories = null;
        if (activityInfo != null && activityInfo.calories != null) {
            sessionCalories = activityInfo.calories.toFloat() - mCaloriesBaseline;
            if (sessionCalories < 0) {
                sessionCalories = 0.0;
            }
        } else if (dayInfo != null && dayInfo.calories != null) {
            sessionCalories = dayInfo.calories.toFloat() - mCaloriesBaseline;
            if (sessionCalories < 0) {
                sessionCalories = 0.0;
            }
        }

        var stress = null;
        var respiration = null;
        if (dayInfo != null) {
            stress = dayInfo.stressScore;
            respiration = dayInfo.respirationRate;
        }

        var oxygen = null;
        if (sensorInfo != null && sensorInfo.oxygenSaturation != null) {
            oxygen = sensorInfo.oxygenSaturation;
        } else if (activityInfo != null && activityInfo.currentOxygenSaturation != null) {
            oxygen = activityInfo.currentOxygenSaturation;
        }

        var energyRate = null;
        if (activityInfo != null && activityInfo.energyExpenditure != null) {
            energyRate = activityInfo.energyExpenditure;
        }

        var clockText = formatClockTime(System.getClockTime());

        return {
            :sessionActive => mSessionActive,
            :phase => mCurrentPhase,
            :phaseLabel => phaseLabel(mCurrentPhase),
            :isWarming => (mCurrentPhase == PHASE_WARMING),
            :pageIndex => mCurrentPageIndex,
            :pageCount => PAGE_COUNT,
            :elapsedSec => getElapsedSeconds(),
            :phaseElapsedSec => getPhaseElapsedSeconds(),
            :totalWarmSec => mTotalWarmSec,
            :totalCoolSec => mTotalCoolSec,
            :warmCycles => mWarmCycles,
            :coolCycles => mCoolCycles,
            :timeAlarmMin => mTimeAlarmMin,
            :soundsEnabled => mSoundsEnabled,
            :vibrationsEnabled => mVibrationsEnabled,
            :fitModeLabel => fitModeLabel(),

            // Page 1
            :heartRate => heartRate,
            :heartRateZone => hrZone,
            :temperatureC => (mHasTemperature ? mCurrentTempC : null),
            :batteryDays => stats.batteryInDays,
            :temperatureBars => getTemperatureBarCount(mCurrentTempC),

            // Page 2
            :sessionSteps => sessionSteps,
            :daySteps => daySteps,
            :sessionCalories => sessionCalories,

            // Page 3
            :stressScore => stress,
            :energyRate => energyRate,

            // Page 4
            :respirationRate => respiration,
            :oxygenSaturation => oxygen,

            // Page 5
            :clockText => clockText,
            :batteryPercent => stats.battery
        };
    }

    function getSummary() {
        var summary = {
            :durationSec => getElapsedSeconds(),
            :totalWarmSec => mTotalWarmSec,
            :totalCoolSec => mTotalCoolSec,
            :warmCycles => mWarmCycles,
            :coolCycles => mCoolCycles,
            :fitSaved => mLastFitSaveSuccess,
            :localSaved => mLastLocalSaveSuccess,
            :savedCount => mSavedSessionCount,
            :fitModeLabel => fitModeLabel(),
            :timeAlarmMin => mTimeAlarmMin
        };

        mLastSummary = summary;
        return summary;
    }

    function getLastSummary() {
        if (mLastSummary != null) {
            return mLastSummary;
        }
        return getSummary();
    }

    function saveSummary(summary) {
        try {
            Storage.setValue(STORAGE_KEY_LAST_SUMMARY, summary);
            mLastSummary = summary;
            return true;
        } catch (e) {
            return false;
        }
    }

    function setTimeAlarmMin(value) {
        var nextValue = value.toNumber();
        if (nextValue < 5) {
            nextValue = 5;
        }
        mTimeAlarmMin = nextValue;
        persistSettings();
    }

    function setSoundsEnabled(value) {
        mSoundsEnabled = (value == true);
        persistSettings();
    }

    function setVibrationsEnabled(value) {
        mVibrationsEnabled = (value == true);
        persistSettings();
    }

    function setFirstPhase(value) {
        if (value == PHASE_COOLING) {
            mFirstPhase = PHASE_COOLING;
        } else {
            mFirstPhase = PHASE_WARMING;
        }
        persistSettings();
    }

    function setFitFileMode(value) {
        if (value == FIT_MODE_HEALTH_MONITORING) {
            mFitFileMode = FIT_MODE_HEALTH_MONITORING;
        } else {
            mFitFileMode = FIT_MODE_RECOMMENDED;
        }
        persistSettings();
    }

    function getTimeAlarmMin() {
        return mTimeAlarmMin;
    }

    function getSoundsEnabled() {
        return mSoundsEnabled;
    }

    function getVibrationsEnabled() {
        return mVibrationsEnabled;
    }

    function getFirstPhase() {
        return mFirstPhase;
    }

    function getFitFileMode() {
        return mFitFileMode;
    }

    function didCurrentPhaseAlarmTrigger() {
        return mAlarmTriggeredForCurrentPhase;
    }

    function setPhaseElapsedForTest(seconds) {
        mPhaseStartMs = System.getTimer() - (seconds * 1000);
    }

    function fitModeLabel() {
        if (mFitFileMode == FIT_MODE_HEALTH_MONITORING) {
            return "Health monitoring";
        }
        return "Recommended";
    }

    function phaseLabel(phase) {
        if (phase == PHASE_COOLING) {
            return "Cooling";
        }
        return "Warming";
    }

    function getStoredNumber(key, fallback) {
        try {
            var value = Storage.getValue(key);
            if (value instanceof Number || value instanceof Float || value instanceof String) {
                return value.toNumber();
            }
        } catch (e) {
        }
        return fallback;
    }

    function getStoredBoolean(key, fallback) {
        try {
            var value = Storage.getValue(key);
            if (value instanceof Boolean) {
                return value;
            }
            if (value instanceof Number) {
                return value != 0;
            }
        } catch (e) {
        }
        return fallback;
    }

    function persistSettings() {
        try {
            Storage.setValue(STORAGE_KEY_TIME_ALARM_MIN, mTimeAlarmMin);
            Storage.setValue(STORAGE_KEY_SOUNDS_ENABLED, mSoundsEnabled);
            Storage.setValue(STORAGE_KEY_VIBRATIONS_ENABLED, mVibrationsEnabled);
            Storage.setValue(STORAGE_KEY_FIRST_PHASE, mFirstPhase);
            Storage.setValue(STORAGE_KEY_FIT_FILE_MODE, mFitFileMode);
        } catch (e) {
        }
    }

    function captureBaselines() {
        var dayInfo = getActivityMonitorInfoSafe();
        if (dayInfo != null && dayInfo.steps != null) {
            mStepsBaseline = dayInfo.steps;
        } else {
            mStepsBaseline = 0;
        }

        var activityInfo = getActivityInfoSafe();
        if (activityInfo != null && activityInfo.calories != null) {
            mCaloriesBaseline = activityInfo.calories.toFloat();
        } else if (dayInfo != null && dayInfo.calories != null) {
            mCaloriesBaseline = dayInfo.calories.toFloat();
        } else {
            mCaloriesBaseline = 0.0;
        }
    }

    function enableSensors() {
        if (!(Toybox has :Sensor)) {
            return;
        }

        var requested = [];

        if (Sensor has :SENSOR_HEARTRATE) {
            requested.add(Sensor.SENSOR_HEARTRATE);
        }
        if (Sensor has :SENSOR_TEMPERATURE) {
            requested.add(Sensor.SENSOR_TEMPERATURE);
        }
        if (Sensor has :SENSOR_PULSE_OXIMETRY) {
            requested.add(Sensor.SENSOR_PULSE_OXIMETRY);
        } else if (Sensor has :SENSOR_ONBOARD_PULSE_OXIMETRY) {
            requested.add(Sensor.SENSOR_ONBOARD_PULSE_OXIMETRY);
        }

        try {
            Sensor.setEnabledSensors(requested);
        } catch (e) {
        }
    }

    function disableSensors() {
        if (!(Toybox has :Sensor)) {
            return;
        }

        try {
            Sensor.setEnabledSensors([]);
        } catch (e) {
        }
    }

    function refreshTemperature() {
        var sensorInfo = getSensorInfoSafe();
        if (sensorInfo != null && sensorInfo.temperature != null) {
            mCurrentTempC = sensorInfo.temperature.toFloat();
            mHasTemperature = true;
        }
    }

    function startFitRecording() {
        if (!(Toybox has :ActivityRecording)) {
            mFitSession = null;
            return;
        }

        try {
            mFitSession = ActivityRecording.createSession({
                :name => SESSION_NAME,
                :sport => getRecordingSport(),
                :subSport => getRecordingSubSport()
            });
            if (mFitSession != null) {
                mFitSession.start();
            }
        } catch (e) {
            mFitSession = null;
        }
    }

    function stopFitRecording() {
        if (mFitSession != null) {
            try {
                mFitSession.stop();
                mLastFitSaveSuccess = mFitSession.save();
            } catch (e) {
                mLastFitSaveSuccess = false;
            }
            mFitSession = null;
        }
    }

    function getRecordingSport() {
        if (mFitFileMode == FIT_MODE_HEALTH_MONITORING) {
            if (Activity has :SPORT_HEALTH_MONITORING) {
                return Activity.SPORT_HEALTH_MONITORING;
            }
            return Activity.SPORT_GENERIC;
        }

        return Activity.SPORT_TRAINING;
    }

    function getRecordingSubSport() {
        if (mFitFileMode == FIT_MODE_HEALTH_MONITORING) {
            if (Activity has :SUB_SPORT_BREATHING) {
                return Activity.SUB_SPORT_BREATHING;
            }
            return Activity.SUB_SPORT_GENERIC;
        }

        if (Activity has :SUB_SPORT_YOGA) {
            return Activity.SUB_SPORT_YOGA;
        }
        return Activity.SUB_SPORT_GENERIC;
    }

    function commitCurrentPhaseTime() {
        var phaseSeconds = getPhaseElapsedSeconds();
        if (phaseSeconds < 0) {
            phaseSeconds = 0;
        }

        if (mCurrentPhase == PHASE_WARMING) {
            mTotalWarmSec += phaseSeconds;
        } else {
            mTotalCoolSec += phaseSeconds;
        }
    }

    function maybeTriggerPhaseAlert() {
        if (!mSessionActive || mAlarmTriggeredForCurrentPhase) {
            return;
        }

        var phaseElapsed = getPhaseElapsedSeconds();
        if (phaseElapsed >= (mTimeAlarmMin * 60)) {
            triggerAlert();
            mAlarmTriggeredForCurrentPhase = true;
        }
    }

    function triggerAlert() {
        if (Toybox has :Attention) {
            if (mVibrationsEnabled && Attention has :vibrate && Attention has :VibeProfile) {
                try {
                    Attention.vibrate([
                        new Attention.VibeProfile(100, 400),
                        new Attention.VibeProfile(0, 140),
                        new Attention.VibeProfile(100, 400)
                    ]);
                } catch (e1) {
                }
            }

            if (mSoundsEnabled && Attention has :playTone && Attention has :TONE_TIME_ALERT) {
                try {
                    Attention.playTone(Attention.TONE_TIME_ALERT);
                } catch (e2) {
                }
            }
        }
    }

    function getActivityInfoSafe() {
        if (!(Toybox has :Activity)) {
            return null;
        }

        try {
            return Activity.getActivityInfo();
        } catch (e) {
            return null;
        }
    }

    function getActivityMonitorInfoSafe() {
        if (!(Toybox has :ActivityMonitor)) {
            return null;
        }

        try {
            return ActivityMonitor.getInfo();
        } catch (e) {
            return null;
        }
    }

    function getSensorInfoSafe() {
        if (!(Toybox has :Sensor)) {
            return null;
        }

        try {
            return Sensor.getInfo();
        } catch (e) {
            return null;
        }
    }

    function getHeartRate(activityInfo, sensorInfo) {
        if (activityInfo != null && activityInfo.currentHeartRate != null) {
            return activityInfo.currentHeartRate;
        }
        if (sensorInfo != null && sensorInfo.heartRate != null) {
            return sensorInfo.heartRate;
        }
        return null;
    }

    function getHeartRateZone(heartRate) {
        if (heartRate == null) {
            return null;
        }

        if (!(Toybox has :UserProfile)) {
            return null;
        }

        try {
            var zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC);
            if (zones == null || zones.size() < 6) {
                return null;
            }

            var hr = heartRate.toNumber();
            if (hr <= zones[1]) {
                return 1;
            }
            if (hr <= zones[2]) {
                return 2;
            }
            if (hr <= zones[3]) {
                return 3;
            }
            if (hr <= zones[4]) {
                return 4;
            }
            return 5;
        } catch (e) {
            return null;
        }
    }

    function getTemperatureBarCount(tempC) {
        if (tempC == null) {
            return 0;
        }

        var threshold = tempC.toFloat();
        if (threshold < 41.0) {
            return 0;
        }

        var bars = ((threshold - 41.0) / 4.0).toNumber() + 1;
        if (bars > 6) {
            bars = 6;
        }
        return bars;
    }

    function formatClockTime(clockTime) {
        if (clockTime == null) {
            return "--:--";
        }

        var hour = clockTime.hour;
        var minute = clockTime.min;

        var hourText = hour.toString();
        var minuteText = minute.toString();

        if (hour < 10) {
            hourText = "0" + hourText;
        }
        if (minute < 10) {
            minuteText = "0" + minuteText;
        }

        return hourText + ":" + minuteText;
    }
}
