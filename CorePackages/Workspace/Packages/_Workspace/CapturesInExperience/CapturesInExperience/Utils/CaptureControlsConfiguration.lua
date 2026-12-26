local Package = script.Parent.Parent
local parent = Package.Parent

local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Cryo = require(parent.Cryo)
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)

local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue
local getLocalUserId = require(Package.Utils.getLocalUserId)

local Constants = require(Package.Constants)

local captureControlsAppStorageEnabled = game:GetEngineFeature("CaptureControlsAppStorageEnabled")

local vector2 = Vector2.new(1, 0.5)

local CaptureControlsConfiguration = {}
local v = {}

local gameId = tostring(game.GameId)
local localUserId = getLocalUserId(Players)

local defineFastInt = game:DefineFastInt("CaptureControlsStoredAnchorPoints", 100)

function CaptureControlsConfiguration.getStoredSnapAnchorPoint(): Vector2
	if not captureControlsAppStorageEnabled or not localUserId then
		return vector2
	end

	local success, result = pcall(function()
		return AppStorageService:GetItem(Constants.CaptureControlsPositionStorageKey)
	end)

	if not success then
		return vector2
	end

	local success2, result2 = pcall(function()
		return HttpService:JSONDecode(result)
	end)

	if not success2 then
		return vector2
	end

	v = result2

	local deepValue = getDeepValue(result2, string.format("%s.%s", localUserId, gameId))

	return if not deepValue then vector2 else Vector2.new(deepValue.X, deepValue.Y)
end

function CaptureControlsConfiguration.setStoredSnapAnchorPoint(storedSnapAnchorPoint: Vector2)
	if not captureControlsAppStorageEnabled or not localUserId then
		return
	end

	local v2 = {
		X = storedSnapAnchorPoint.X,
		Y = storedSnapAnchorPoint.Y,
		timestamp = os.time(),
	}

	local v3 = v[localUserId] or {}

	v3[gameId] = v2

	local keys = Cryo.Dictionary.keys(v3)
	if #keys > defineFastInt then
		local sorted = Cryo.List.sort(keys, function(a, b)
			return v3[a].timestamp > v3[b].timestamp
		end)

		local set = Cryo.List.toSet(Cryo.List.removeRange(sorted, defineFastInt + 1, #sorted))

		v3 = Cryo.Dictionary.filter(v3, function(_, key)
			return set[key]
		end)
	end

	local value = Cryo.Dictionary.union(v, { [localUserId] = v3 })

	AppStorageService:SetItem(Constants.CaptureControlsPositionStorageKey, HttpService:JSONEncode(value))
	v = value
end

return CaptureControlsConfiguration