local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent

local React = dependencies.React
local usePYMKCarouselUserButtons = require(Package.Components.PYMKUser.usePYMKCarouselUserButtons)
local DirectRecommendationTypes = require(Package.Common.DirectRecommendationTypes)

local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps
local FFlagPYMKViewProfileAfterAccept = require(Package.Flags.FFlagPYMKViewProfileAfterAccept)

local UserList = require(parent.UserList)

local EntityType = UserList.Enums.EntityType

local function usePrimaryCta(data)
	local pymkCarouselUserButtons = usePYMKCarouselUserButtons({
		userId = data.entityId,
		showToast = data.showToast,
		fireAnalyticsEvent = data.fireAnalyticsEvent,
		absolutePosition = data.absolutePosition,
		contactId = if data.entityType == EntityType.Contact then data.entityId else nil,
		recommendation =
			if FFlagPymkCarouselExtendProps or FFlagLuaAppEnableSduiHomePage then data.recommendation else nil,

		onViewProfile = if FFlagPYMKViewProfileAfterAccept then data.onViewProfile else nil,
	})

	return React.useMemo(function()
		local result = pymkCarouselUserButtons()
		local entry = result[1]

		if not entry then
			return nil
		end

		return {
			type = entry.buttonType,
			onActivated = entry.onActivated,
			isDisabled = entry.isDisabled,
			isLoading = entry.isLoading,
			icon = nil,
			focusEventName = entry.focusEvent,
			disabledReason = nil,
		}
	end, { pymkCarouselUserButtons })
end

return usePrimaryCta