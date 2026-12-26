local parent = script.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local ReducerTypes = require(parent.Types.ReducerTypes)

local v = { prefillDiscoverabilitySetting = false }

return function(p)
	local networkingUserSettings = p.networkingUserSettings

	return Rodux.createReducer(v, {
		[networkingUserSettings.GetUserSettingsMetadata.Succeeded.name] = function(_, p)
			return {
				prefillDiscoverabilitySetting = p.responseBody and p.responseBody.prefillDiscoverabilitySetting,
			}
		end,
	})
end