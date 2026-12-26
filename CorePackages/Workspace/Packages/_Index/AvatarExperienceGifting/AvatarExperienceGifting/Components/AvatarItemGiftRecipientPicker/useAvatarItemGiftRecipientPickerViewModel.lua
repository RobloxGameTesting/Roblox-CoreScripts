local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local Foundation = require(parent.Foundation)
local Gifting = require(parent.Gifting)
local useNavigation = require(parent.Navigation).useNavigation

local AvatarItemGiftRecipientPickerView = require(script.Parent.AvatarItemGiftRecipientPickerView)
local buildGiftItem = require(AvatarExperienceGifting.Utils.buildGiftItem)
local GiftSendFlowNavigationOverrides = require(AvatarExperienceGifting.Types.GiftSendFlowNavigationOverrides)

local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local closeGiftSendFlow = AvatarExperienceNavigation.Utils.closeGiftSendFlow
local debounce = AvatarExperienceCommon.Utils.debounce
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local useTokens = Foundation.Hooks.useTokens

local Constants = Gifting.Constants
local GiftState = Gifting.Enums.GiftState
local useGiftRecipients = Gifting.Hooks.useGiftRecipients

local RecipientPickerStrings = Constants.RecipientPickerStrings

local function useAvatarItemGiftRecipientPickerViewModel(p)
	local navigation = useNavigation()
	local avatarRoute = useAvatarRoute()
	local tokens = useTokens()

	local param = navigation.getParam("collectibleItemId")

	local giftItem = React.useMemo(function()
		return buildGiftItem(param)
	end, { param })

	local result = React.useMemo(function()
		return if giftItem ~= nil then { giftItem } else nil
	end, { giftItem })

	local closeSendFlow = if p then p.closeSendFlow else nil
	local onClose = React.useCallback(function()
		if closeSendFlow then
			closeSendFlow()
		else
			closeGiftSendFlow(navigation)
		end
	end, { navigation, closeSendFlow })

	local callback = React.useCallback(function(recipientId: number)
		navigation.navigate(AvatarScreen.SendGiftReview, {
			collectibleItemId = param,
			recipientId = recipientId,
		})
	end, { navigation, param })

	local searchText, setSearchText = React.useState("")
	local state, setState = React.useState("")
	local debounce2 = React.useMemo(function()
		return debounce(setState, 0.25)
	end, {})
	local onSearchChanged = React.useCallback(function(p: string)
		setSearchText(p)
		debounce2(p)
	end, { debounce2 })

	local giftRecipients = useGiftRecipients(result, state)
	local rows = React.useMemo(function()
		local result = {}
		for _, recipient in giftRecipients.recipients do
			table.insert(result, {
				userId = tostring(recipient.userId),
				displayName = recipient.displayName,
				username = recipient.username,
				isAvailable = true,
			})
		end
		return result
	end, { giftRecipients.recipients })

	local onRecipientSelected = React.useCallback(function(p: string)
		local number = tonumber(p)
		if number == nil then
			return
		end
		callback(number)
	end, { callback })

	local state2 = React.useMemo(function()
		if giftRecipients.isLoading then
			return { state = GiftState.Loading }
		end

		if giftRecipients.hasFailed then
			return {
				state = GiftState.Error,
				titleText = RecipientPickerStrings.ErrorTitle,
				bodyText = RecipientPickerStrings.ErrorBody,
				retryLabel = RecipientPickerStrings.RetryLabel,
				onRetry = giftRecipients.retry,
			}
		end

		if #rows == 0 then
			return {
				state = GiftState.Empty,
				titleText = RecipientPickerStrings.EmptyTitle,
				bodyText = RecipientPickerStrings.EmptyBody,
			}
		end

		return nil
	end, { giftRecipients.isLoading, giftRecipients.hasFailed, giftRecipients.retry, rows })

	local sectionTitle = React.useMemo(function(): string
		local count = 0
		for _, recipient in giftRecipients.recipients do
			if recipient.userRelationship == Gifting.Enums.UserRelationship.Friend then
				count += 1
			end
		end
		return string.format(RecipientPickerStrings.FriendsSectionTitleFormat, count)
	end, { giftRecipients.recipients })

	local v = avatarRoute.isVisible and avatarRoute.current.key == navigation.state.key

	return {
		isVisible = giftItem ~= nil and v,
		pickerProps = {
			isOpen = true,
			titleText = RecipientPickerStrings.SheetTitle,
			searchPlaceholder = RecipientPickerStrings.SearchPlaceholder,
			searchText = searchText,
			isSearchVisible = not (giftRecipients.hasFailed and state == ""),
			onSearchChanged = onSearchChanged,
			sectionTitle = sectionTitle,
			rows = rows,
			state = state2,
			onRecipientSelected = onRecipientSelected,
			unavailableLabel = RecipientPickerStrings.UnavailableLabel,
			avatarBackgroundStyle = tokens.Color.Shift.Shift_200,
			onClose = onClose,
		},
	}
end

return useAvatarItemGiftRecipientPickerViewModel