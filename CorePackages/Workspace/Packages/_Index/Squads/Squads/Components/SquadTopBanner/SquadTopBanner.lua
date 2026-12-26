local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local Cryo = require(parent.Cryo)
local UserProfiles = require(parent.UserProfiles)

local HorizontalFacepileGroup = require(Squads.Common.HorizontalFacepileGroup)
local dependencies = require(Squads.dependencies)
local FFlagIntroduceTopBannerPartyStates = require(Squads.Flags.FFlagIntroduceTopBannerPartyStates)
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)
local SquadActivityEnum = require(Squads.Enums.SquadActivityEnum)

local Foundation = dependencies.Foundation
local React = dependencies.React
local SharedFlags = dependencies.SharedFlags

local squadCoordinationUIChangesExperimentation = dependencies.SocialExperiments.SquadCoordinationUIChangesExperimentation
local useLocalization = dependencies.Hooks.useLocalization

local Constants = require(parent.SquadsCore.Constants)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId

local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local fFlagDebugAppChatEnableDomLocators = SharedFlags.FFlagDebugAppChatEnableDomLocators
	or SharedFlags.FFlagLuaAppAddTestIdsForArrow
local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local useLastActiveParticipant
if GetFFlagEnableCrossExpVoice() then
	local CrossExperienceVoice = require(parent.CrossExperienceVoice)
	useLastActiveParticipant = CrossExperienceVoice.Hooks.useLastActiveParticipant
end

function SquadTopBanner(props)
	React.useEffect(function()
		squadCoordinationUIChangesExperimentation.logExposure()
	end, {})

	local lastActiveParticipant
	if FFlagIntroduceTopBannerPartyStates and GetFFlagEnableCrossExpVoice() then
		lastActiveParticipant = useLastActiveParticipant()
	end

	local userId = lastActiveParticipant and lastActiveParticipant.userId or nil

	local tokens = useTokens()

	local currentSquadParentChannelId
	if FFlagIntroduceTopBannerPartyStates then
		currentSquadParentChannelId = nil
	else
		currentSquadParentChannelId = useCurrentSquadParentChannelId()
	end

	local squadExternalContract
	if FFlagIntroduceTopBannerPartyStates then
		squadExternalContract = nil
	else
		squadExternalContract = React.useContext(SquadExternalContractContext)
	end

	local v = FFlagIntroduceTopBannerPartyStates and ""
		or squadExternalContract.useParentChannelTitleSelector(currentSquadParentChannelId or "")
		or ""

	local localUserId = useLocalUserId()

	local combinedName

	local result = React.useMemo(function()
		if
			props.parentChannelType == Constants.CONVERSATION_CHANNEL_ONE_TO_ONE_TYPE
			and props.parentChannelParticipants
		then
			for _, parentChannelParticipant in ipairs(props.parentChannelParticipants) do
				if parentChannelParticipant ~= localUserId then
					return parentChannelParticipant
				end
			end
		end

		return ""
	end, { props.parentChannelParticipants, props.parentChannelType, localUserId })

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = result ~= "" and { result } or {},
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})

	if userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, result or "") or ""
	end

	local flag = not props.parentChannelType
		or props.parentChannelType == Constants.CONVERSATION_CHANNEL_ONE_TO_ONE_TYPE
			and result ~= ""
			and not combinedName

	local result2
	local images
	if FFlagIntroduceTopBannerPartyStates then
		local localization = useLocalization({
			waitingForOthers = "Feature.Squads.Label.WaitingForOthers",
			numberInTheParty = "Feature.Squads.Label.PartyCountStatus",
			loading = "Feature.Squads.Label.Loading",
			waitingForCombinedName = "Feature.Squads.Label.WaitingForCombinedName",
		})

		result2 = React.useMemo(function()
			if flag then
				return localization.loading
			end
			if
				props.parentChannelType == Constants.CONVERSATION_CHANNEL_ONE_TO_ONE_TYPE
				and combinedName
				and #props.squadMemberList < 2
			then
				return localization.waitingForCombinedName:gsub("{(.-)}", { combinedName = combinedName })
			end
			if props.parentChannelType == Constants.CONVERSATION_CHANNEL_GROUP_TYPE and #props.squadMemberList < 2 then
				return localization.waitingForOthers
			end
			return localization.numberInTheParty:gsub("{(.-)}", { partyCount = tostring(#props.squadMemberList) })
		end, {
			flag,
			localization,
			combinedName,
			props.parentChannelType,
			props.squadMemberList,
		})

		local callback = React.useCallback(function()
			local result = {}

			if localUserId == "-1" or not props.squadMemberList then
				return result
			end

			for _, squadMember in ipairs(props.squadMemberList) do
				if tostring(squadMember) ~= localUserId then
					table.insert(result, tostring(squadMember))
				end
			end

			table.insert(result, localUserId)
			return result
		end, { props.squadMemberList })

		images = React.useMemo(function()
			local result = callback()

			return Cryo.List.map(result, function(p)
				return getStandardSizeAvatarHeadShotRbxthumb(p)
			end)
		end, { callback })
	end

	return React.createElement(Foundation.View, {
		Size = UDim2.new(1, 0, 1, 0),
		backgroundStyle = tokens.Color.None,
		testId = if fFlagDebugAppChatEnableDomLocators then Constants.SQUAD_TOP_BANNER_TEST_ID else nil,
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, tokens.Gap.Small),
			VerticalAlignment = Enum.VerticalAlignment.Center,
		},
	}, {
		Icon = if not FFlagIntroduceTopBannerPartyStates
			then React.createElement("Frame", {
				Size = UDim2.fromOffset(20, 20),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				React.createElement(Foundation.Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					size = 28,
					name = "three-people",
					style = tokens.Color.Extended.Gray.Gray_100,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-top-banner--icon" or nil,
				}),
			})
			else nil,

		HorizontalFacepileGroup = if FFlagIntroduceTopBannerPartyStates
			then React.createElement(
				View,
				{ tag = "auto-xy", BackgroundTransparency = 1, LayoutOrder = 1 },
				{
					React.createElement(HorizontalFacepileGroup, {
						avatarSize = tokens.Size.Size_600,
						images = images,
						testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-top-banner--facepile" or nil,
					}),
				}
			)
			else nil,

		Title = React.createElement(Foundation.Text, {
			AutomaticSize = Enum.AutomaticSize.XY,
			textStyle = tokens.Color.Extended.Gray.Gray_100,
			fontStyle = tokens.Typography.TitleMedium,
			backgroundStyle = tokens.Color.None,
			LayoutOrder = 2,
			Text = if FFlagIntroduceTopBannerPartyStates then result2 else v,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-top-banner--title" or nil,
		}, {
			UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		}),
		Avatar = if not FFlagIntroduceTopBannerPartyStates and userId
			then React.createElement(Foundation.Image, {
				LayoutOrder = 3,
				Size = UDim2.fromOffset(24, 24),
				backgroundStyle = tokens.Color.Extended.Gray.Gray_700,
				cornerRadius = UDim.new(0, tokens.Radius.Circle),
				Image = getStandardSizeAvatarHeadShotRbxthumb(tostring(userId)),
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-top-banner--last-active-avatar" or nil,
			})
			else nil,
	})
end

return React.memo(SquadTopBanner)