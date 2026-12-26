local Package = script.Parent.Parent

local CheckMomentsEligibility = require(Package.Thunks.CheckMomentsEligibility)
local Constants = require(Package.Constants)

local FFlagCapturesInExpLazyMomentsEligibility = require(Package.Flags.FFlagCapturesInExpLazyMomentsEligibility)

local object = if FFlagCapturesInExpLazyMomentsEligibility then setmetatable({}, { __mode = "k" }) else nil
return function(key: number, seconds: number, key2: number?)
	return function(object2)
		local v = object[object2] or {}
		object[object2] = v
		local v2 = v[key] or {}
		v[key] = v2

		local v3 = if key2 then v2[key2] else nil
		if v3 and v3.isKnownInTime ~= nil then
			return v3.isKnownInTime
		end

		local result = object2:dispatch(CheckMomentsEligibility(key))

		local done = false
		result:andThen(function()
			done = true
		end)

		if v3 == nil then
			local v4 = {
				deadline = os.clock() + seconds,
			}
			v3 = v4
			if key2 then
				for k, v5 in v2 do
					if os.clock() - v5.deadline > Constants.CaptureSaveTimeout then
						v2[k] = nil
					end
				end
				v2[key2] = v4
			end
		end
		assert(v3, "wait is set above")

		while v3.isKnownInTime == nil and not done and os.clock() < v3.deadline do
			task.wait()
		end

		if v3.isKnownInTime == nil then
			local entry = object2:getState()[Constants.RoduxKey].MomentsEligibility.byUniverseId[key]
			v3.isKnownInTime = type(entry) == "boolean"
		end

		return v3.isKnownInTime == true
	end
end