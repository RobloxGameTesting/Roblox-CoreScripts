local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Enums = require(parent.ProfilePlatform.Enums)

local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local Localization = require(parent.Localization)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local UserLib = require(parent.UserLib)
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local Constants = UserLib.Utils.Constants
local VerifiedBadges = require(parent.VerifiedBadges)

local MouseIconOverrideService = require(parent.CoreScriptsCommon).MouseIconOverrideService
local useScreenSize = require(parent.CoreScriptsRoactCommon).useScreenSize

local LoadableImage = UIBlox.App.Loading.LoadableImage

local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local useLocalization = Localization.Hooks.useLocalization
local useAbbreviatedNumberLocalization = Localization.Hooks.useAbbreviatedNumberLocalization

local Text = Foundation.Text
local View = Foundation.View
local Skeleton = Foundation.Skeleton
local useTokens = Foundation.Hooks.useTokens

local Types = require(Groups.Common.Types)
local constants = require(Groups.Common.constants)

local keys = {
	[Enums.DisabledReasons.BannedFromCommunity] = "subTextBannedFromCommunity",
	[Enums.DisabledReasons.CommunityIsClosed] = "subTextGroupClosed",
	[Enums.DisabledReasons.MaxCommunitiesJoined] = "subTextPremiumMaxGroups",
	[Enums.DisabledReasons.AccountCreatedLessThanOneDay] = "subTextRequiresAccountTenureTooltipOneDay",
	[Enums.DisabledReasons.AccountCreatedLessThanThreeDays] = "subTextRequiresAccountTenureTooltipThreeDays",
	[Enums.DisabledReasons.AccountCreatedLessThanOneWeek] = "subTextRequiresAccountTenureTooltipOneWeek",
	[Enums.DisabledReasons.AccountCreatedLessThanOneMonth] = "subTextRequiresAccountTenureTooltipOneMonth",
	[Enums.DisabledReasons.AccountCreatedLessThanThreeMonths] = "subTextRequiresAccountTenureTooltipThreeMonths",
	[Enums.DisabledReasons.InsufficientVerificationLevelHigh] = "subTextInsufficientVerificationLevelHigh",
	[Enums.DisabledReasons.InsufficientVerificationLevelMedium] = "subTextInsufficientVerificationLevelMedium",
	[Enums.DisabledReasons.InsufficientVerificationLevelLow] = "subTextInsufficientVerificationLevelLow",
}

local function GroupJoinPrompt(props)
	local tokens = useTokens()
	local v = props.enableInputDelayed == nil or props.enableInputDelayed
	local screenSize = useScreenSize()

	local x = if screenSize.Y < constants.SMALL_SCREEN_HEIGHT_THRESHOLD
		then constants.THUMBNAIL_SIZE_SMALL
		else constants.THUMBNAIL_SIZE

	local data = props.data
	local flag = data == nil

	local groupName = if data then data.groupName else nil
	local ownerName = if data then data.ownerName else nil
	local ownerIsVerified = if data then data.ownerIsVerified else false
	local membersCount = if data then data.membersCount else 0
	local isAlreadyMember = if data then data.isAlreadyMember else false
	local hasPendingRequest = if data then data.hasPendingRequest else false
	local isEligible = if data then data.isEligible else false
	local disabledReason = if data then data.disabledReason else nil
	local v2 = not data or data.hasSocialModules == nil or data.hasSocialModules

	local localization = useLocalization({
		joinGroup = "Feature.Groups.Action.JoinGroup",
		followGroup = "Feature.Groups.Action.Follow",
		notNowButton = "Feature.Groups.Action.NotNow",
		closeButton = "Feature.Groups.Action.Close",

		titleJoin = { "Feature.Groups.Title.Join", groupName = groupName or "" },
		titleFollow = { "Feature.Groups.Title.Follow", groupName = groupName or "" },
		titleAlreadyRequested = { "Feature.Groups.Title.RequestedToJoin", groupName = groupName or "" },
		titleAlreadyMember = { "Feature.Groups.Title.AlreadyMember", groupName = groupName or "" },
		titleAlreadyFollowing = { "Feature.Groups.Title.AlreadyFollowing", groupName = groupName or "" },
		titleUnableToJoin = { "Feature.Groups.Title.UnableToJoin", groupName = groupName or "" },

		ownerBy = { "Feature.Groups.Label.ByOwnerWithFormat", ownerName = ownerName or "" },
		members = "Feature.Groups.Heading.Members",
		followers = "Feature.Groups.Heading.Followers",
		subTextPendingRequest = "Feature.Groups.Description.JoinGroupPending",
		subTextBannedFromCommunity = "Feature.Groups.Message.BannedFromGroup",
		subTextGroupClosed = "Feature.Groups.Message.GroupClosed",
		subTextPremiumMaxGroups = "Feature.Groups.Description.PremiumMaxGroups",
		subTextRequiresAccountTenureTooltipOneDay = "Feature.Groups.Description.RequiresAccountTenureTooltipOneDay",
		subTextRequiresAccountTenureTooltipThreeDays = "Feature.Groups.Description.RequiresAccountTenureTooltipThreeDays",
		subTextRequiresAccountTenureTooltipOneWeek = "Feature.Groups.Description.RequiresAccountTenureTooltipOneWeek",
		subTextRequiresAccountTenureTooltipOneMonth = "Feature.Groups.Description.RequiresAccountTenureTooltipOneMonth",
		subTextRequiresAccountTenureTooltipThreeMonths = "Feature.Groups.Description.RequiresAccountTenureTooltipThreeMonths",
		subTextInsufficientVerificationLevelHigh = "Feature.Groups.Modal.ContentTextHigh",
		subTextInsufficientVerificationLevelMedium = "Feature.Groups.Modal.ContentTextMedium",
		subTextInsufficientVerificationLevelLow = "Feature.Groups.Modal.ContentTextLow",
		subTextNotEligible = "Feature.Groups.Description.NotEligibleToJoin",
	})

	React.useEffect(function()
		MouseIconOverrideService.push("GroupJoinPromptOverride", Enum.OverrideMouseIconBehavior.ForceShow)

		return function()
			MouseIconOverrideService.pop("GroupJoinPromptOverride")
		end
	end, {})

	local ref = React.useRef(nil)
	local state, setState = React.useState(nil)
	local ref2 = React.useRef(nil)
	local state2, setState2 = React.useState(nil)

	React.useEffect(function()
		local absoluteSizeChangedConnection
		if ref.current then
			local current = ref.current
			if current.AbsoluteSize.X > 0 then
				setState(current.AbsoluteSize.X)
			end
			absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if current.AbsoluteSize.X > 0 and current.AbsoluteSize.X ~= state then
					setState(current.AbsoluteSize.X)
				end
			end)
		end
		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
				absoluteSizeChangedConnection = nil
			end
		end
	end, { state })

	React.useEffect(function()
		local absoluteSizeChangedConnection
		if ref2.current then
			local current = ref2.current
			if current.AbsoluteSize.X > 0 then
				setState2(current.AbsoluteSize.X)
			end
			absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if current.AbsoluteSize.X > 0 and current.AbsoluteSize.X ~= state2 then
					setState2(current.AbsoluteSize.X)
				end
			end)
		end
		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
				absoluteSizeChangedConnection = nil
			end
		end
	end, { state2 })

	local text = React.useMemo(function()
		if hasPendingRequest then
			return localization.subTextPendingRequest
		end

		if not isAlreadyMember and not isEligible and disabledReason then
			local disabledReason2 = Enums.DisabledReasons[disabledReason]
			if disabledReason2 then
				local key = keys[disabledReason2]
				if key then
					return localization[key]
				end
			end

			return localization.subTextNotEligible
		end

		return nil
	end, { localization, isAlreadyMember, hasPendingRequest, isEligible, disabledReason })

	local text2 = React.useMemo(function()
		if flag then
			return nil
		end

		local v = if v2 then localization.titleJoin else localization.titleFollow
		if isAlreadyMember then
			v = if v2 then localization.titleAlreadyMember else localization.titleAlreadyFollowing
		elseif hasPendingRequest then
			v = localization.titleAlreadyRequested
		elseif not isEligible then
			v = localization.titleUnableToJoin
		end

		if v then
			return v
		end
		return groupName
	end, { localization, groupName, isAlreadyMember, hasPendingRequest, isEligible, v2, flag })

	local font = tokens.Typography.HeadingSmall.Font
	local fontSize = tokens.Typography.HeadingSmall.FontSize
	local bodyMediumFont = tokens.Typography.BodyMedium.Font
	local bodyMediumFontSize = tokens.Typography.BodyMedium.FontSize
	local medium = tokens.Padding.Medium

	local textSize = React.useMemo(function()
		if text2 and text2 ~= "" and state and state > 0 then
			local textSize = GetTextSize(
				text2,
				fontSize,
				font,
				Vector2.new(state, math.huge),
				{ addTemporaryPadding = false }
			)
			return textSize
		end
		return nil
	end, { text2, state, font, fontSize })

	local textSize2 = React.useMemo(function()
		if text and state2 and state2 > 0 then
			local x = state2 - medium * 2
			if x > 0 then
				local textSize = GetTextSize(
					text,
					bodyMediumFontSize,
					bodyMediumFont,
					Vector2.new(x, math.huge),
					{ addTemporaryPadding = false }
				)
				return textSize
			end
		end
		return nil
	end, { text, state2, bodyMediumFont, bodyMediumFontSize, medium })

	local result = React.useMemo(function()
		local v = {}
		if textSize then
			v.title = textSize
		end
		if textSize2 then
			v.subText = textSize2
		end
		return v
	end, { textSize, textSize2 })

	local rbxthumb = if props.groupId
		then getRbxthumbWithTypeSizeAndOptions(
			tostring(props.groupId),
			Constants.RbxthumbTypes.GroupIcon,
			constants.THUMBNAIL_SIZE
		)
		else nil

	local callback = React.useCallback(function()
		if rbxthumb then
			return (React.createElement(
				View,
				{ tag = "col size-full-0 auto-y align-x-center", LayoutOrder = 0 },
				{
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Padding.Medium),
						PaddingBottom = UDim.new(0, tokens.Padding.Medium),
					}),
					ImageContainer = React.createElement(View, { Size = UDim2.new(0, x, 0, x) }, {
						UISizeConstraint = React.createElement("UISizeConstraint", {
							MaxSize = Vector2.new(x, x),
						}),
						LoadableImage = React.createElement(LoadableImage, {
							Size = UDim2.fromScale(1, 1),
							Image = rbxthumb,
							BackgroundTransparency = 1,
							useShimmerAnimationWhileLoading = true,
							showFailedStateWhenLoadingFailed = true,
							cornerRadius = UDim.new(0, tokens.Radius.Medium),
						}),
					}),
				}
			))
		end
		return nil
	end, { rbxthumb, tokens, x })

	local callback2 = React.useCallback(function()
		return React.createElement(View, {
			tag = "col size-full-0 auto-y",
			LayoutOrder = 1,
			ref = ref,
		}, {
			TitleText = if text2 and text2 ~= "" and not flag and result and result.title
				then React.createElement(Text, {
					tag = "text-align-x-left",
					Text = text2,
					TextWrapped = true,
					fontStyle = tokens.Typography.HeadingSmall,
					textStyle = tokens.Color.Content.Emphasis,
					Size = UDim2.fromOffset(math.ceil(result.title.X), math.ceil(result.title.Y)),
					AutomaticSize = Enum.AutomaticSize.None,
				}, {
					UISizeConstraint = React.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(state or math.huge, math.huge),
					}),
				})
				elseif text2 and text2 ~= "" and not flag then React.createElement(Text, {
					tag = "size-full-0 auto-y text-align-x-left",
					Text = text2,
					TextWrapped = true,
					fontStyle = tokens.Typography.HeadingSmall,
					textStyle = tokens.Color.Content.Emphasis,
				})
				elseif flag then React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, fontSize),
				})
				else nil,
		})
	end, { text2, flag, result, state, tokens, ref, fontSize })

	local callback3 = React.useCallback(function()
		if ownerName ~= nil and ownerName ~= "" and not flag then
			return (React.createElement(
				View,
				{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
				{
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Padding.XSmall),
					}),
					Content = React.createElement(VerifiedBadges.EmojiWrapper, {
						emoji = if ownerIsVerified then VerifiedBadges.emoji.verified else "",
						size = UDim2.new(1, 0, 0, 0),
						automaticSize = Enum.AutomaticSize.Y,
						horizontalAlignment = Enum.HorizontalAlignment.Left,
					}, {
						Text = React.createElement(Text, {
							tag = "size-full-0 auto-y text-body-medium text-align-x-left",
							Text = localization.ownerBy,
							TextWrapped = true,
						}),
					}),
				}
			))
		end
		if flag then
			return (React.createElement(
				View,
				{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
				{
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Padding.XSmall),
					}),
					Shimmer = React.createElement(Skeleton, {
						Size = UDim2.new(0.6, 0, 0, bodyMediumFontSize),
					}),
				}
			))
		end
		return nil
	end, { ownerName, ownerIsVerified, flag, tokens, localization, bodyMediumFontSize })

	local abbreviatedNumberLocalization = useAbbreviatedNumberLocalization(membersCount)

	local callback4 = React.useCallback(
		function()
			return React.createElement(View, {
				tag = "col size-full-0 auto-y",
				LayoutOrder = 3,
				ref = ref2,
			}, {
				UIPadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, tokens.Padding.Medium),
				}),
				Content = if flag
					then React.createElement(Skeleton, {
						Size = UDim2.new(0.4, 0, 0, bodyMediumFontSize),
					})
					elseif text ~= nil and result and result.subText then React.createElement(Text, {
						tag = "text-body-medium text-align-x-left",
						Text = text,
						TextWrapped = true,
						Size = UDim2.fromOffset(math.ceil(result.subText.X), math.ceil(result.subText.Y)),
						AutomaticSize = Enum.AutomaticSize.None,
					}, {
						UISizeConstraint = React.createElement("UISizeConstraint", {
							MaxSize = Vector2.new(
								if state2 then state2 - tokens.Padding.Medium * 2 else math.huge,
								math.huge
							),
						}),
					})
					elseif text ~= nil then React.createElement(Text, {
						tag = "size-full-0 auto-y text-body-medium text-align-x-left",
						Text = text,
						TextWrapped = true,
					})
					elseif membersCount and membersCount > 0 then React.createElement(Text, {
						tag = "size-full-0 auto-y text-body-medium text-align-x-left",
						Text = abbreviatedNumberLocalization .. " "
							.. (if v2 then localization.members else localization.followers),
						TextWrapped = true,
					})
					else nil,
			})
		end,
		{
			flag,
			text,
			result,
			state2,
			tokens,
			membersCount,
			abbreviatedNumberLocalization,
			v2,
			localization,
			ref2,
			bodyMediumFontSize,
		}
	)

	local state3, setState3 = React.useState(false)

	local onActivated = React.useCallback(function()
		if not state3 then
			setState3(true)
			if props.onJoin then
				props.onJoin()
			end
		end
	end, { props.onJoin })

	local callback5 = React.useCallback(function()
		if not state3 and props.onClose then
			props.onClose()
		end
	end, { props.onClose, state3 })

	local actions = React.useMemo(function()
		if flag then
			return {
				{
					variant = ButtonVariant.Standard,
					isLoading = true,
					isDisabled = true,
				},
			}
		end
		if isAlreadyMember or not isEligible or hasPendingRequest then
			return {
				{
					variant = ButtonVariant.Standard,
					text = localization.closeButton,
					onActivated = callback5,
					isDisabled = state3,
				},
			}
		end

		return {
			{
				variant = ButtonVariant.Emphasis,
				text = v2 and localization.joinGroup or localization.followGroup,
				onActivated = onActivated,
				inputDelay = if v then constants.ACCEPT_DELAY_SECONDS else nil,
				isLoading = state3,
				isDisabled = state3,
			},
			{
				variant = ButtonVariant.Standard,
				text = localization.notNowButton,
				onActivated = callback5,
				isDisabled = state3,
			},
		}
	end, {
		localization,
		onActivated,
		callback5,
		v,
		hasPendingRequest,
		isEligible,
		isAlreadyMember,
		state3,
		v2,
	})

	return React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		onClose = callback5,
	}, {
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 1 },
			{
				Content = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y" },
					{
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 0),
						}),
						GroupImage = callback(),
						Title = callback2(),
						OwnerName = callback3(),

						SubContent = callback4(),
					}
				),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 2,
			actions = actions,
		}),
	})
end

return GroupJoinPrompt