local CrossExperience = script:FindFirstAncestor("CrossExperience")
local ExperienceService = game:GetService("ExperienceService")
local HttpService = game:GetService("HttpService")

local logEvent = require(CrossExperience.Analytics.CrossExperienceAnalytics).logEvent
local Constants = require(CrossExperience.Constants)
local getMemStorageKey = require(CrossExperience.Utils.getMemStorageKey)
local EventNames = require(CrossExperience.Analytics.EventNames)
local Logger = require(CrossExperience.Logger)
local Types = require(CrossExperience.Types)

local dependencies = require(CrossExperience.dependencies)
local fFlagFixCrossExperienceVoiceExecutePrint = dependencies.SharedFlags.FFlagFixCrossExperienceVoiceExecutePrint

local function fn() end

local function execute(p: string, p2, callback, callback2)
	local success, result = pcall(function()
		ExperienceService:ExecuteCrossExperienceCall(p, p2, function(p)
			if callback then
				callback(p)
			end
		end, function(p: string)
			if fFlagFixCrossExperienceVoiceExecutePrint then
				Logger:warning("Error executing call: {}", p)
			else
				print("[CrossExperience] Error executing call", p)
			end
			if callback2 then
				callback2(p)
			end
		end)
	end)

	if not success then
		if fFlagFixCrossExperienceVoiceExecutePrint then
			Logger:warning("Error executing call pcall: {} {}", p, result)
		else
			print("[CrossExperience] Error executing call pcall", p, result)
		end
		if callback2 then
			callback2("[CrossExperience] Error executing call pcall")
		end
	end
end

local function notifyWithCallbacks(p, p2, fn2, fn3)
	local v = {
		eventName = p.NOTIFY,
		clientTimeStamp = os.time(),
		cevJoinAttemptId = getMemStorageKey(Constants.CEV_JOIN_ATTEMPT_ID_KEY),
	}

	logEvent(EventNames.NotifyObserver, v)
	execute(p.NOTIFY, p2, fn2, fn3)
end

local function notify(a, b)
	notifyWithCallbacks(a, b, fn, fn)
end

local function addObserverWithCallbacks(experienceType, p, callback, _, fn2): string
	local observerId = HttpService:GenerateGUID(false)
	logEvent(EventNames.AddObserver, {
		eventName = p.ADD_OBSERVER,
		clientTimeStamp = os.time(),
		cevJoinAttemptId = getMemStorageKey(Constants.CEV_JOIN_ATTEMPT_ID_KEY),
	})
	execute(p.ADD_OBSERVER, {
		observerId = observerId,
		experienceType = experienceType,
	}, callback, fn2)
	return observerId
end

local function addObserver(experienceType, p, callback)
	return addObserverWithCallbacks(experienceType, p, callback, fn, fn)
end

local function removeObserverWithCallbacks(experienceType, p, observerId: string, fn2, fn3)
	logEvent(EventNames.RemoveObserver, {
		eventName = p.REMOVE_OBSERVER,
		clientTimeStamp = os.time(),
		cevJoinAttemptId = getMemStorageKey(Constants.CEV_JOIN_ATTEMPT_ID_KEY),
	})
	execute(p.REMOVE_OBSERVER, {
		observerId = observerId,
		experienceType = experienceType,
	}, fn2, fn3)
end

local function removeObserver(experienceType, p, observerId: string)
	return removeObserverWithCallbacks(experienceType, p, observerId, fn, fn)
end

return {
	execute = execute,
	notify = notify,
	notifyWithCallbacks = notifyWithCallbacks,
	addObserver = addObserver,
	addObserverWithCallbacks = addObserverWithCallbacks,
	removeObserver = removeObserver,
	removeObserverWithCallbacks = removeObserverWithCallbacks,
}