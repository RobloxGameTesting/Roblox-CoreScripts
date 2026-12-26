local Squads = script:FindFirstAncestor("Squads")

local dependencies = require(Squads.dependencies)

local parent = Squads.Parent
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local UIBlox = require(parent.UIBlox)
local UserProfiles = require(parent.UserProfiles)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local BuilderIcons = require(parent.BuilderIcons)
local Hooks = require(parent.SquadsCore.Hooks)

local Foundation = dependencies.Foundation
local React = dependencies.React
local SharedFlags = dependencies.SharedFlags

local useLocalization = dependencies.Hooks.useLocalization
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceType = require(parent.DataHydration).Presence.PresenceEnums.PresenceType
local useParticipant = CrossExperienceVoice.Hooks.useParticipant
local useIsVoiceConnected = CrossExperienceVoice.Hooks.useIsVoiceConnected
local useIsActiveParticipant = CrossExperienceVoice.Hooks.useIsActiveParticipant
local useAnimatedTransparency = CrossExperienceVoice.Hooks.useAnimatedTransparency
local useIsParticipantMuted = CrossExperienceVoice.Hooks.useIsParticipantMuted
local useIsVoiceConnecting = CrossExperienceVoice.Hooks.useIsVoiceConnecting
local useIsMicPermissionsError = CrossExperienceVoice.Hooks.useIsMicPermissionsError
local useIsParticipantInOtherAudioContext = CrossExperienceVoice.Hooks.useIsParticipantInOtherAudioContext
local useIsParticipantMutedLocally = CrossExperienceVoice.Hooks.useIsParticipantMutedLocally
local useTokens = Foundation.Hooks.useTokens
local useSquadUserDropdownMenuButtons = require(Squads.Hooks.useSquadUserDropdownMenuButtons)

local useIsLocalPlayerPartyVoiceEligible = Hooks.useIsLocalPlayerPartyVoiceEligible
local useIsUserPartyVoiceEligible = Hooks.useIsUserPartyVoiceEligible
local useIsCurrentSquadPartyVoiceEligible = Hooks.useIsCurrentSquadPartyVoiceEligible

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local ModelTypes = require(Squads.Common.ModelTypes)
local SquadUserPartyStatus = require(Squads.Enums.SquadUserPartyStatus)

local SquadLobbyUserOverflowMenuContainer = require(Squads.Components.SquadLobby.SquadLobbyUserOverflowMenu.SquadLobbyUserOverflowMenuContainer)

local defineFastInt = game:DefineFastInt("PartyVoiceActivityIndicatorDebounceMs", 100)
local defineFastInt2 = game:DefineFastInt("PartyVoiceActivityIndicatorAnimationMs", 100)

local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagSquadMemberJoinDialogAndOverflowMenu = require(Squads.Flags.FFlagSquadMemberJoinDialogAndOverflowMenu)
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber

local function SquadLobbyUserCard(props)
	local localization = useLocalization({
		connectingText = "Feature.Squads.Label.Connecting",
		inExperiencePresenceText = "Common.Presence.Label.InExperience",
		invitedText = "Feature.Squads.Description.Invited",
		noResponseText = "Feature.Squads.Description.NoResponse",
		onlinePresenceText = "Common.Presence.Label.Online",
	})

	local tokens = useTokens()

	local transparency, fn = useAnimatedTransparency(1, defineFastInt2, Enum.EasingStyle.Cubic)

	local isRobloxSubscriber = useIsRobloxSubscriber(if FFlagEnableBlackbirdCheck then tostring(props.user.userId) else nil)

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { tostring(props.user.userId) },
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})
	local combinedName = ""
	if userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, props.user.userId)
	end

	local standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(tostring(props.user.userId))
	local text = `--social-squad-lobby-user-card-{props.user.userId}`

	local getPresenceByUserId = useGetPresenceByUserId(tostring(props.user.userId))
	local v = getPresenceByUserId and getPresenceByUserId.userPresenceType == presenceType.InGame
	local v2

	if v then
		local lastLocation = getPresenceByUserId and getPresenceByUserId.lastLocation
		if lastLocation and lastLocation ~= "" then
			v2 = lastLocation
		else
			v2 = localization.inExperiencePresenceText
		end
	else
		v2 = localization.onlinePresenceText
	end
	local isConnecting = props.isConnecting
	local localUserId = tonumber(useLocalUserId()) or 0
	local flag = localUserId == props.user.userId

	local isActiveParticipant = false

	local v3 = false
	local v4 = false

	local v5 = false
	local v6 = false
	local v7 = false

	local isVoiceChangerActive = false

	if GetFFlagEnableCrossExpVoice() then
		local isVoiceConnected = useIsVoiceConnected()
		local isMicPermissionsError = useIsMicPermissionsError()
		local participant = useParticipant(props.user.userId)
		v6 = useIsVoiceConnecting() and flag
		isActiveParticipant = useIsActiveParticipant(props.user.userId)
		local isLocalPlayerPartyVoiceEligible = useIsLocalPlayerPartyVoiceEligible()
		local isUserPartyVoiceEligible = useIsUserPartyVoiceEligible(props.user.userId)
		local flag2 = useIsCurrentSquadPartyVoiceEligible() == true
		local flag3 = useIsParticipantMutedLocally(props.user.userId) == true

		v7 = isUserPartyVoiceEligible and flag2 and not flag and flag3

		v5 = useIsParticipantMuted(props.user.userId) and not v7
		local flag4 = useIsParticipantInOtherAudioContext(localUserId, props.user.userId) == true

		v3 = flag2
			and isLocalPlayerPartyVoiceEligible
			and isUserPartyVoiceEligible
			and (not isVoiceConnected or not participant or flag4 or isMicPermissionsError)

		v4 = flag2 and isLocalPlayerPartyVoiceEligible and not isUserPartyVoiceEligible
		if FFlagEnablePartyVoiceChangersInLua and participant then
			isVoiceChangerActive = participant.isVoiceChangerActive
		else
			isVoiceChangerActive = false
		end
	end
	local debounce = React.useMemo(function()
		return CrossExperienceVoice.Utils.debounce(function(p: number)
			fn(p)
		end, defineFastInt)
	end, {})

	React.useEffect(function()
		if GetFFlagEnableCrossExpVoice() then
			if isActiveParticipant then
				debounce.cancel()
				fn(0)
			else
				debounce.call(1)
			end
		end
	end, { isActiveParticipant })

	local text2 = React.useMemo(
		function()
			if props.user.partyStatus == SquadUserPartyStatus.NoResponse then
				return localization.noResponseText
			elseif props.user.partyStatus == SquadUserPartyStatus.Invited then
				return localization.invitedText
			elseif isConnecting or v6 then
				return localization.connectingText
			end
			return v2
		end,
		{
			props.user and props.user.partyStatus,
			v2,
			isConnecting,
			v6,
			localization.noResponse,
			localization.invitedText,
			localization.connectingText,
		}
	)

	local presenceIcon = React.useMemo(function()
		if props.user.partyStatus == SquadUserPartyStatus.Invited then
			return React.createElement(Foundation.View, { tag = "auto-xy" }, {
				LoadingIcon = React.createElement(Foundation.Loading, {
					LayoutOrder = 1,
					size = IconSize.Small,
					Padding = tokens.Padding.XSmall,
					testId = if FFlagSquadsEnableFoundationTestIds then `{text}--loading` else nil,
				}),
			})
		elseif props.user.partyStatus == SquadUserPartyStatus.NoResponse then
			return nil
		elseif isConnecting or v6 then
			return React.createElement(Foundation.View, { tag = "auto-xy" }, {
				LoadingIcon = React.createElement(Foundation.Loading, {
					LayoutOrder = 1,
					size = IconSize.Small,
					Padding = tokens.Padding.XSmall,
					testId = if FFlagSquadsEnableFoundationTestIds then `{text}--loading` else nil,
				}),
			})
		end
		if v then
			return React.createElement(Foundation.Icon, {
				LayoutOrder = 1,
				name = "icons/common/play",
				size = IconSize.Small,
				style = tokens.Color.Content.Emphasis,
				testId = if FFlagSquadsEnableFoundationTestIds then `{text}--in-game-icon` else nil,
			})
		end
		return nil
	end, { props.user and props.user.partyStatus, isConnecting, v6, v, text })

	local name = React.useMemo(function()
		if combinedName ~= "" then
			return (React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, tokens.Gap.XSmall + 2),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				BlockedIcon = if props.isBlocked
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 1,
						name = "icons/status/unavailable_small",
						size = IconSize.Small,
						style = tokens.Color.Extended.Red.Red_800,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--blocked-icon` else nil,
					})
					else nil,

				MutedLocallyIcon = if v7
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 2,
						name = "icons/controls/voice/microphone_off_small_dark",
						size = IconSize.Small,
						style = tokens.Color.Extended.Red.Red_800,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--muted-locally-icon` else nil,
					})
					else nil,

				MutedIcon = if v5
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 3,
						name = "icons/controls/microphoneMute_small",
						size = IconSize.Small,
						style = tokens.Color.Content.Emphasis,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--muted-icon` else nil,
					})
					else nil,

				NotVoiceParticipantIcon = if v3
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 4,
						name = "icons/controls/headphoneDeafen_small",
						size = IconSize.Small,
						style = tokens.Color.Content.Emphasis,
						testId =
							if FFlagSquadsEnableFoundationTestIds then `{text}--not-voice-participant-icon` else nil,
					})
					else nil,

				NotEligibleVoiceParticipant = if v4
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 5,
						name = "icons/controls/headphoneDeafen_small",
						size = IconSize.Small,
						style = tokens.Color.System.Warning,
						testId = if FFlagSquadsEnableFoundationTestIds
							then `{text}--not-eligible-voice-participant-icon`
							else nil,
					})
					else nil,

				VoiceChangerActiveIcon = if FFlagEnablePartyVoiceChangersInLua and isVoiceChangerActive
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 6,
						size = IconSize.Small,
						name = BuilderIcons.Icon.DiamondSimplified,
						style = tokens.Color.Content.Emphasis,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--voice-changer-icon` else nil,
					})
					else nil,

				NameTextLabel = if not FFlagEnableBlackbirdCheck
					then React.createElement(Foundation.Text, {
						AutomaticSize = Enum.AutomaticSize.Y,
						backgroundStyle = tokens.Color.None,
						colorstyle = tokens.Color.Content.Emphasis,
						fontStyle = tokens.Typography.TitleMedium,
						LayoutOrder = if FFlagEnablePartyVoiceChangersInLua then 7 else 6,
						Text = combinedName,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextWrapped = false,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--name` else nil,
					}, {
						UIFlexItem = React.createElement("UIFlexItem", {
							FlexMode = Enum.UIFlexMode.Fill,
						}),
					})
					else nil,

				NameAndBadge = if FFlagEnableBlackbirdCheck
					then React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.fromScale(0, 0),
						BackgroundTransparency = 1,
						LayoutOrder = if FFlagEnablePartyVoiceChangersInLua then 7 else 6,
					}, {
						Layout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							Padding = UDim.new(0, tokens.Gap.XSmall),
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						FlexFill = React.createElement("UIFlexItem", {
							FlexMode = Enum.UIFlexMode.Fill,
						}),
						NameText = React.createElement(Foundation.Text, {
							AutomaticSize = Enum.AutomaticSize.XY,
							backgroundStyle = tokens.Color.None,
							colorstyle = tokens.Color.Content.Emphasis,
							fontStyle = tokens.Typography.TitleMedium,
							LayoutOrder = 1,
							Text = combinedName,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Center,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextWrapped = false,
							testId = if FFlagSquadsEnableFoundationTestIds then `{text}--name` else nil,
						}, {
							UIFlexItem = React.createElement("UIFlexItem", {
								FlexMode = Enum.UIFlexMode.Shrink,
							}),
						}),
						SubscriptionBadge = if isRobloxSubscriber
							then React.createElement(Foundation.Icon, {
								LayoutOrder = 2,
								size = IconSize.Small,
								name = Foundation.Enums.IconName.RobloxPlus,
								style = tokens.Color.Content.Emphasis,
								testId =
									if FFlagSquadsEnableFoundationTestIds then `{text}--subscription-badge` else nil,
							})
							else nil,
					})
					else nil,
			}))
		end

		return nil
	end, {
		combinedName,
		v5,
		v7,
		props.isBlocked,
		tokens,
		v3,
		v4,
		if FFlagEnablePartyVoiceChangersInLua then isVoiceChangerActive else nil,
		if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
		text,
	})

	local element = React.useMemo(function()
		return React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, tokens.Gap.XSmall),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			PresenceIcon = presenceIcon,
			PresenceTextLabel = React.createElement(Foundation.Text, {
				AutomaticSize = Enum.AutomaticSize.Y,
				backgroundStyle = tokens.Color.None,
				colorstyle = tokens.Color.Content.Default,
				fontStyle = tokens.Typography.BodyMedium,
				LayoutOrder = 2,
				Text = text2,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = false,
				testId = if FFlagSquadsEnableFoundationTestIds then `{text}--presence` else nil,
			}, {
				UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
			}),
		})
	end, {
		isConnecting,
		v6,
		v,
		localization.connectingText,
		v2,
		tokens,
		presenceIcon,
		text2,
		text,
	})

	local squadUserDropdownMenuButtons = useSquadUserDropdownMenuButtons(props.user.userId, props.isInExperience)
	local flag2 = #squadUserDropdownMenuButtons < 1
	local flag3 = not flag and not flag2
	local hasIndex = false
	if FFlagSquadMemberJoinDialogAndOverflowMenu then
		flag3 = not flag
		hasIndex = table.find(squadUserDropdownMenuButtons, "JoinButton") ~= nil
	end
	local openSquadVoiceAbuseReport = props.openSquadVoiceAbuseReport

	local isDisabled = isConnecting
		or v6
		or props.user.partyStatus == SquadUserPartyStatus.Invited
		or props.user.partyStatus == SquadUserPartyStatus.NoResponse

	local callback = React.useCallback(function()
		if FFlagSquadMemberJoinDialogAndOverflowMenu and not hasIndex then
			return
		end
		if props.onActivated then
			props.onActivated(tostring(props.user.userId))
		end
	end, { props.onActivated, props.user.userId, hasIndex })

	return React.createElement(Foundation.View, {
		LayoutOrder = props.layoutOrder,
		Size = props.size,
		backgroundStyle = tokens.Color.Surface.Surface_200,
		cornerRadius = UDim.new(0, tokens.Radius.Medium),
		isDisabled = isDisabled,
		onActivated = if props.onActivated and flag3 then callback else nil,
		stateLayer = if FFlagSquadMemberJoinDialogAndOverflowMenu and not hasIndex
			then { affordance = StateLayerAffordance.None }
			else nil,

		testId = if FFlagSquadsEnableFoundationTestIds then text else nil,
	}, {
		AvatarImage = React.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(96, 96),
			BackgroundColor3 = tokens.Color.Shift.Shift_300.Color3,
			BackgroundTransparency = tokens.Color.Shift.Shift_300.Transparency,
			Image = standardSizeAvatarHeadShotRbxthumb,
			ZIndex = 0,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),

		GradientFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0.5),
			Position = UDim2.fromScale(0, 1),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = tokens.Color.Surface.Surface_100.Color3,
			BackgroundTransparency = tokens.Color.Surface.Surface_100.Transparency,
			ZIndex = 1,
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			}),
			UIGradient = React.createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}, {}),
		}),

		InactiveOverlay = if isConnecting or v3 or v6 or props.user.partyStatus == SquadUserPartyStatus.Invited or props.user.partyStatus == SquadUserPartyStatus.NoResponse
			then React.createElement(Foundation.View, {
				tag = "size-full radius-medium",
				backgroundStyle = {
					Color3 = tokens.Color.Surface.Surface_100.Color3,
					Transparency = 0.25,
				},
			}, {})
			else nil,

		TextContainer = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, tokens.Padding.Medium),
				PaddingLeft = UDim.new(0, tokens.Padding.Medium),
				PaddingRight = UDim.new(0, tokens.Padding.Medium),
				PaddingTop = UDim.new(0, tokens.Padding.Medium),
			}),
			Name = name,
			Presence = if not props.isBlocked then element else nil,
		}),

		OverflowMenu = if FFlagSquadMemberJoinDialogAndOverflowMenu and not flag and not isDisabled and openSquadVoiceAbuseReport
			then React.createElement(SquadLobbyUserOverflowMenuContainer, {
				userId = tostring(props.user.userId),
				isInExperience = props.isInExperience,
				openSquadVoiceAbuseReport = openSquadVoiceAbuseReport,
			})
			else nil,

		ActiveBorder = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium - 4),
			}),
			UIStroke = React.createElement("UIStroke", {
				Thickness = 4,
				Color = tokens.Color.Extended.Green.Green_800.Color3,
				Transparency = transparency,
			}),
		}),

		DefaultBorder = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -2, 1, -2),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium - 1),
			}),
			UIStroke = React.createElement("UIStroke", {
				Thickness = 1,
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = transparency:map(function(value)
					return if value < 0.9 then 1 else tokens.Color.Stroke.Default.Transparency
				end),
			}),
		}),
	})
end

return SquadLobbyUserCard