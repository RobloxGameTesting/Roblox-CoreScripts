local ProfileCtaService = script:FindFirstAncestor("ProfileCtaService")
local parent = ProfileCtaService.Parent

local DataHydration = require(parent.DataHydration)
local ProfileCTAStore = DataHydration.Profile.ProfileCTAStore

local createProfileCTAEventListener = require(script.Parent.createProfileCTAEventListener)

local function createProfileCTAService()
	local count = 0
	local set = {}
	local profileCTAStore = ProfileCTAStore.get()

	local function refetchCTA(key: string) -- 1 equivalent call inferred from this helper
		profileCTAStore.getCTA(key, true)
	end

	local function handleCTAUpdate(key: string)
		if count > 0 then
			refetchCTA(key) -- inferred equivalent call
		else
			set[key] = true
		end
	end

	createProfileCTAEventListener(handleCTAUpdate)

	local function enableRealTimeUpdates() -- 1 equivalent call inferred from this helper
		count += 1
	end

	local function disableRealTimeUpdates() -- 1 equivalent call inferred from this helper
		count -= 1

		if count < 0 then
			error(
				"ProfileCTAService: disableRealTimeUpdates called more times than enableRealTimeUpdates. consumerConnectionCount: "
					.. tostring(count)
			)
		end
	end

	local function connectRealTimeUpdates()
		enableRealTimeUpdates() -- inferred equivalent call

		local done = false

		return {
			Disconnect = function()
				if done then
					return
				end
				done = true
				disableRealTimeUpdates() -- inferred equivalent call
			end,
		}
	end

	local function getProfileCTA(key: string)
		local flag = false
		if set[key] then
			flag = true
			set[key] = nil
		end
		return profileCTAStore.getCTA(key, flag)
	end

	local function getProfileCTAs(list)
		local dict = {}
		for _, item in ipairs(list) do
			if set[item] then
				dict[item] = true
				set[item] = nil
			else
				dict[item] = false
			end
		end
		return profileCTAStore.getBatchCTAs(list, dict)
	end

	return {
		connectRealTimeUpdates = connectRealTimeUpdates,
		getProfileCTA = getProfileCTA,
		getProfileCTAs = getProfileCTAs,
	}
end

return createProfileCTAService()