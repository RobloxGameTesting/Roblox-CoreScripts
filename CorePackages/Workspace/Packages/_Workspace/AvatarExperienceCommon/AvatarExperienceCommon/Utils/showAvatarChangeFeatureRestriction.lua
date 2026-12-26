local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)
local showFeatureRestriction = require(parent.UniversalFeatureRestrictions.showFeatureRestriction)
local getTimeoutStatusStore = require(AvatarExperienceCommon.Stores.TimeoutStatusStore.getTimeoutStatusStore)

local FFlagAXTimeoutAcknowledgementGating = require(parent.AvatarExperienceFlags).FFlagAXTimeoutAcknowledgementGating

local function showAvatarChangeFeatureRestriction()
	if FFlagAXTimeoutAcknowledgementGating then
		task.spawn(function()
			showFeatureRestriction(AbuseVector.AvatarChange, {
				onAcknowledgementSuccess = function()
					local timeoutStatusStore = getTimeoutStatusStore(false)

					if not timeoutStatusStore.clearStatusIfServed() then
						timeoutStatusStore.refreshStatus()
					end
				end,
			})
		end)
		return
	end

	showFeatureRestriction(AbuseVector.AvatarChange)
end

return showAvatarChangeFeatureRestriction