local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Toast = UIBlox.App.Dialog.Toast
local useStyle = UIBlox.Core.Style.useStyle
local Colors = UIBlox.App.Style.Colors
local Cryo = require(parent.Cryo)
local CoPlayFooter = UIBlox.App.Tile.ExperienceTileMetadata.CoPlayFooter
local getLocalizedStrings = require(parent.NotificationsCommon).LocalizationHelper.getLocalizedStrings
local SocialContextToastAnalyticsActionTypes = require(SocialContextToasts.Enums.SocialContextToastAnalyticsActionTypes)
local SocialContextToastEvents = require(SocialContextToasts.SocialContextToastEvents)

local vector2 = Vector2.new(48, 48)
local vector2_2 = Vector2.new(36, 36)

local function makeCoPlayFooter(users, style, showEmphasisBorder) -- 1 equivalent call inferred from this helper
	return function(p)
		local offset = p.Size.X.Offset

		local v = if #users == 1 then offset else (offset - -9) / 2
		return React.createElement(CoPlayFooter, {
			users = users,
			size = p.Size,
			faceGroupCount = 1,
			showEmphasisBorder = showEmphasisBorder,
			styleProps = {
				faceWidth = v,
				faceHeight = v,
				faceGroupGap = -9,
				badgeHeight = v,
				badgeBorderColor = style.Theme.SystemPrimaryContent,
				faceBorderColor = style.Theme.SystemPrimaryContent,
				faceBackgroundColor = { Colors.Smoke, Transparency = 0 },
				showEmphasisBorder = showEmphasisBorder,
			},
		})
	end
end

local v = { areUsersActive = true }

local function ToastWrapper(props)
	local joined = Cryo.Dictionary.join(v, props)

	local analyticsProps = joined.analyticsProps
	local callback = React.useCallback(function()
		local friendId
		if joined.userIdList then
			friendId = table.concat(joined.userIdList)
		end
		SocialContextToastEvents(analyticsProps.eventIngest, {
			toastType = analyticsProps.toastType,
			friendId = friendId,
			universeId = analyticsProps.gameId,
			placeId = analyticsProps.placeId,
			actionType = SocialContextToastAnalyticsActionTypes.ForceDismissed,
		})
	end)

	if joined.onActivated == nil then
		joined.onActivated = callback
	end

	local style = useStyle()
	local localizedStrings = getLocalizedStrings(joined.toastStrings)

	local userIdList = joined.userIdList
	return React.createElement(Toast, {
		duration = 6,
		toastContent = {
			iconImage = userIdList and makeCoPlayFooter(userIdList, style, joined.areUsersActive) or nil, -- inferred equivalent call
			toastTitle = localizedStrings.label,
			iconSize = if userIdList and #userIdList > 1 then vector2 else vector2_2,
			onActivated = joined.onActivated,
			buttonText = localizedStrings.button,
			buttonType = joined.buttonType,
			onTouchSwipeUp = callback,
		},
	})
end

return ToastWrapper