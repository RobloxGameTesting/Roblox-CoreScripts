local Package = script.Parent.Parent
local parent = Package.Parent

local Promise = require(parent.Promise)

local MomentsEligibilityReceived = require(Package.Actions.MomentsEligibilityReceived)
local Constants = require(Package.Constants)

local FFlagCapturesInExpLazyMomentsEligibility = require(Package.Flags.FFlagCapturesInExpLazyMomentsEligibility)
local FFlagCreateMomentsToast = require(Package.Flags.FFlagCreateMomentsToast)
local FFlagMomentsCaptureEndIxpEnabled = require(Package.Flags.FFlagMomentsCaptureEndIxpEnabled)
local Networking = require(Package.App.Networking)

local ContentSharingNetworking = Networking.ContentSharingNetworking

local object = if FFlagCapturesInExpLazyMomentsEligibility then setmetatable({}, { __mode = "k" }) else nil

return function(experienceId: number)
	return function(object2)
		if not FFlagCreateMomentsToast and not FFlagMomentsCaptureEndIxpEnabled or ContentSharingNetworking == nil then
			return if FFlagCapturesInExpLazyMomentsEligibility then Promise.resolve() else nil
		end

		local state = object2:getState()
		local entry = state[Constants.RoduxKey].MomentsEligibility.byUniverseId[experienceId]
		if type(entry) == "boolean" then
			return if FFlagCapturesInExpLazyMomentsEligibility then Promise.resolve() else nil
		end

		if FFlagCapturesInExpLazyMomentsEligibility then
			local v = object[object2] and object[object2][experienceId]
			if v then
				return v
			end
		end

		local result = object2:dispatch(ContentSharingNetworking.CheckMomentsEligibility.API({
			contentType = "experience",
			experienceId = tostring(experienceId),
		}))
			:andThen(function(p)
				local responseBody = p.responseBody
				object2:dispatch(MomentsEligibilityReceived(
					experienceId,
					type(responseBody) == "table" and responseBody.isEligible == true
				))
			end)
			:catch(function() end)

		if FFlagCapturesInExpLazyMomentsEligibility then
			local v = object[object2] or {}
			object[object2] = v
			v[experienceId] = result
			result:finally(function()
				v[experienceId] = nil
			end)
		end

		return if FFlagCapturesInExpLazyMomentsEligibility then result else nil
	end
end