local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local addUnifiedEventLogging = require(script.Parent.addUnifiedEventLogging)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local v = {
	hasDeferredActions = true,
	sessionTagName = UnifiedEventLogConstants.L2_SESSION_TAG_NAME,
}

local function useUnifiedEventTagging(data)
	local result = React.useMemo(function()
		if FFlagAXUnifiedEventStrictPayloads then
			local options = data.options
			if options == nil then
				return v
			end
			return {
				hasDeferredActions =
					if options.hasDeferredActions == nil then v.hasDeferredActions else options.hasDeferredActions,
				sessionTagName = if options.sessionTagName == nil then v.sessionTagName else options.sessionTagName,
				isSelected = options.isSelected,
				skipImpressionDetection = options.skipImpressionDetection,
				skipTapDetection = options.skipTapDetection,
			}
		end
		return Cryo.Dictionary.join({
			hasDeferredActions = true,
			sessionTagName = UnifiedEventLogConstants.L2_SESSION_TAG_NAME,
		}, data.options or {})
	end, { data.options })

	React.useEffect(function()
		if data.isReady == false then
			return
		end
		addUnifiedEventLogging(data.ref, data.payload, result)
	end, { data.ref, data.payload, data.isReady, result })
end

return useUnifiedEventTagging