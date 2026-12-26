local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)
local RoactRodux = require(parent.RoactRodux)
local RoactAppPolicy = require(parent.UniversalAppPolicy).RoactAppPolicy
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage

local CoreGui = dependencies.CoreGui
local Roact = dependencies.Roact
local TextService = dependencies.TextService
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization
local Foundation = require(parent.Foundation)
local Chip = Foundation.Chip
local Enums = Foundation.Enums
local View = Foundation.View
local Text = Foundation.Text

local Images = UIBlox.App.ImageSet.Images
local ImpressionEvents = require(FriendsLanding.FriendsLandingAnalytics.ImpressionEvents)

local Pill = UIBlox.App.Control.Pill
local withStyle = UIBlox.Style.withStyle
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local filterStates = require(FriendsLanding.Friends.filterStates)
local PillWithAlert = require(FriendsLanding.Components.PillWithAlert)
local ChipFilterGroup = require(FriendsLanding.Components.ChipFilterGroup)

local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local getIconSize = UIBlox.App.ImageSet.getIconSize

local FFlagFixScalingOnFriendsLanding = require(FriendsLanding.Flags.FFlagFixScalingOnFriendsLanding)
local FFlagConnectionManagementChips = require(parent.SharedFlags).FFlagConnectionManagementChips
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FFlagFriendsPageUserListEnabled = require(parent.SharedFlags).FFlagFriendsPageUserListEnabled

local FilterByButton = Roact.PureComponent:extend("FilterByButton")

FilterByButton.defaultProps = {
	analytics = nil,
	layoutOrder = 1,
	onActivated = function() end,
	filter = filterStates.All,
	friendCount = 0,
	inactiveFriendCount = 0,
	isDisabled = false,
	showFriendPruningAlert = false,
	initialShowFriendPruningTooltip = false,
	onTooltipDismissal = function() end,
}

function FilterByButton:init()
	self.state = {
		showFriendPruningTooltip = self.props.initialShowFriendPruningTooltip,
		hasDismissedFriendPruningTooltip = false,
	}

	if FFlagConnectionManagementChips then
		self.state.canAccessTrustedContacts = self.props.canAccessTrustedContacts
	end

	function self.convertFilterToTranslation(filter, data)
		if filter == filterStates.All then
			return data.all
		elseif filter == filterStates.Online then
			return data.online
		elseif filter == filterStates.InExperience then
			return data.inExperience
		elseif filter == filterStates.Offline then
			return data.offline
		elseif filter == filterStates.Inactive then
			return data.inactive
		elseif FFlagConnectionManagementChips and filter == filterStates.Trusted then
			return data.trusted
		end
		return nil
	end

	function self.buildFilterText(filter, props, friendCount)
		local filterToTranslation = self.convertFilterToTranslation(filter, props)
		if friendCount == 0 then
			return filterToTranslation
		end

		return filterToTranslation .. " (" .. friendCount .. ")"
	end

	function self.isSelected(all): boolean
		return all ~= filterStates.All
	end

	function self.dismissFriendPruningTooltip()
		self:setState({
			showFriendPruningTooltip = false,
			hasDismissedFriendPruningTooltip = true,
		})
		self.props.onTooltipDismissal()
	end

	if FFlagConnectionManagementChips then
		function self.onLearnMoreClicked()
			self.props.navigateDown({
				name = AppPage.GenericWebPage,
				detail = "https://en.help.roblox.com/hc/articles/46158344285204",
				extraProps = { title = "" },
			})
		end
	end

	if FFlagConnectionManagementChips then
		function self.getTrustedFilterText(props)
			if self.props.canAccessTrustedContacts then
				return props.doMoreWithTrustedFriends
			end
			return props.trustedFriendsUnavailable
		end
	end
end

function FilterByButton.didMount(p)
	if p.props.initialShowFriendPruningTooltip and p.props.analytics then
		p.props.analytics:impressionEvent(ImpressionEvents.FriendPruningTooltipSeen, {
			friendCount = tostring(p.props.friendCount),
			inactiveFriendCount = tostring(p.props.inactiveFriendCount),
		})
	end
end

function FilterByButton:didUpdate()
	self:setState({
		showFriendPruningTooltip = self.props.initialShowFriendPruningTooltip
			and not self.state.hasDismissedFriendPruningTooltip,
	})
end

function FilterByButton:render()
	return withStyle(function(_)
		local v = FFlagFixScalingOnFriendsLanding and "icons/actions/filter_small" or Images["icons/actions/filter"]
		local state = {
			all = "Feature.Friends.Label.All",
			inactive = "Feature.Friends.Label.FewestInteractions",
			inExperience = "Feature.Friends.Label.InGame",
			tooltipHeader = "Feature.Friends.Label.ManageFriendsList",
			tooltipBody = "Feature.Friends.Label.ManageFriendsListCaption",
			online = "Common.Presence.Label.Online",
			offline = "Common.Presence.Label.Offline",
		}
		if FFlagConnectionManagementChips then
			state.trusted = "Feature.Friends.TrustedConnection.Label.Trusted"
			state.learnMore = "Feature.Chat.Action.LearnMore"
			state.doMoreWithTrustedFriends = "Feature.Friends.Description.DoMoreWithTrustedFriends"
			state.trustedFriendsUnavailable = "Feature.Friends.Description.TrustedFriendsUnavailable"
		end
		return withLocalization(state)(function(props)
			local filter = self.props.filter
			local friendCount = self.props.friendCount
			local isDisabled = self.props.isDisabled
			local onActivated = self.props.onActivated
			local filterText = self.buildFilterText(filter, props, friendCount)
			local maxWidth, webViewSupported
			if FFlagConnectionManagementChips then
				maxWidth = self.props.maxWidth
				webViewSupported = self.props.webViewSupported
			end

			local v2 = {
				headerText = props.tooltipHeader,
				bodyText = props.tooltipBody,
			}
			local v3 = {
				preferredOrientation = TooltipOrientation.Bottom,
				guiTarget = CoreGui,
				active = true,
				DisplayOrder = 2,
			}

			return Roact.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 36),
				LayoutOrder = self.props.layoutOrder,
				BackgroundTransparency = 1,
			}, {
				Button = if self.state.showFriendPruningTooltip
					then withStyle(function(p)
						return withTooltip(v2, v3, function(p2)
							local font = p.Font

							local iconSize = getIconSize(IconSize.Small)
							local baseSize = font.BaseSize
							local fontSize = font.CaptionHeader.RelativeSize * baseSize
							local x = TextService:GetTextSize(
								filterText,
								fontSize,
								font.CaptionHeader.Font,
								Vector2.new(10000, 10000)
							).X
							local v4 = x + 24

							return Roact.createElement("Frame", {
								Size = UDim2.fromOffset(v4 + 4 + iconSize, 28),
								LayoutOrder = self.props.layoutOrder,
								BackgroundTransparency = 1,
								[Roact.Change.AbsoluteSize] = p2,
								[Roact.Change.AbsolutePosition] = p2,
							}, {
								PortalToCoreGui = Roact.createElement(Roact.Portal, {
									target = CoreGui,
								}, {
									ScreenGui = Roact.createElement("ScreenGui", {
										ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
										DisplayOrder = 1,
									}, {
										DismissFriendPruningTooltipButton = Roact.createElement("TextButton", {
											ZIndex = 0,
											BackgroundTransparency = 1,
											Size = UDim2.fromScale(1, 1),
											Text = "",
											[Roact.Event.Activated] = self.dismissFriendPruningTooltip,
											[Roact.Event.TouchSwipe] = self.dismissFriendPruningTooltip,
											[Roact.Event.MouseWheelForward] = self.dismissFriendPruningTooltip,
											[Roact.Event.MouseWheelBackward] = self.dismissFriendPruningTooltip,
										}),
									}),
								}),
								FilterByButtonPillPossiblyWithAlert = if self.props.showFriendPruningAlert
									then Roact.createElement(PillWithAlert, {
										icon = v,
										text = filterText,
										isDisabled = isDisabled,
										isSelected = self.isSelected(filter),
										onActivated = onActivated,
									})
									else Roact.createElement(Pill, {
										icon = v,
										text = filterText,
										isDisabled = isDisabled,
										isSelected = self.isSelected(filter),
										onActivated = onActivated,
									}),
							})
						end)
					end)
					elseif self.props.showFriendPruningAlert then Roact.createElement(PillWithAlert, {
						icon = v,
						text = filterText,
						isDisabled = isDisabled,
						isSelected = self.isSelected(filter),
						onActivated = onActivated,
					})
					elseif FFlagConnectionManagementChips then Roact.createElement(
						View,
						{
							tag = FFlagFriendsPageUserListEnabled
								and "auto-y size-full-0 flex-between gap-large padding-top-large"
								or "auto-y size-full-0 flex-between gap-large padding-top-large padding-bottom-large",
						},
						{
							UISizeConstraint = if maxWidth
								then Roact.createElement("UISizeConstraint", {
									MaxSize = Vector2.new(maxWidth, math.huge),
								})
								else nil,

							Layout = Roact.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							FilterGroup = Roact.createElement(ChipFilterGroup, {
								onActivated = onActivated,
								isDisabled = isDisabled,
								LayoutOrder = 1,
							}),
							EducationText = if filterStates.Trusted == filter
								then Roact.createElement(
									View,
									{ tag = "auto-y size-full-0", LayoutOrder = 2 },
									{
										Layout = Roact.createElement("UIListLayout", {
											FillDirection = Enum.FillDirection.Vertical,
											SortOrder = Enum.SortOrder.LayoutOrder,
											VerticalAlignment = Enum.VerticalAlignment.Top,
										}),
										Content = Roact.createElement(Text, {
											LayoutOrder = 1,
											tag = "auto-y size-full-0 text-caption-medium text-align-x-left text-align-y-top text-wrap",
											Text = self.getTrustedFilterText(props),
										}),
										LearnMore = if webViewSupported and self.props.canAccessTrustedContacts
											then Roact.createElement(
												View,
												{ LayoutOrder = 2, tag = "auto-y size-full-0 padding-top-xsmall" },
												{
													Text = Roact.createElement(Text, {
														tag = "auto-xy text-caption-medium text-align-x-left text-align-y-top",
														RichText = true,
														Text = `<u>{props.learnMore}</u>`,
														onActivated = self.onLearnMoreClicked,
													}),
												}
											)
											else nil,
									}
								)
								else nil,
						}
					)
					elseif FFlagFixScalingOnFriendsLanding then Roact.createElement(Chip, {
						leading = {
							name = v,
							iconName = Enums.IconName.ThreeBarsHorizontalNarrowing,
							position = Enums.IconPosition.Left,
						},
						text = filterText,
						isChecked = self.isSelected(filter),
						onActivated = onActivated,
						isDisabled = isDisabled,
					})
					else Roact.createElement(Pill, {
						icon = v,
						text = filterText,
						isDisabled = isDisabled,
						isSelected = self.isSelected(filter),
						onActivated = onActivated,
					}),
			})
		end)
	end)
end

if FFlagConnectionManagementChips then
	FilterByButton = RoactRodux.connect(function(_, _)
		return {}
	end, function(callback)
		return {
			navigateDown = function(p)
				if FFlagSignalsNavP3Dispatch then
					return navigationCommands.down(navigationCommands.fromLegacyPage(p))
				end
				return callback(NavigateDown(p))
			end,
		}
	end)(FilterByButton)

	return RoactAppPolicy.connect(function(p)
		return { webViewSupported = p.getWebViewSupport() }
	end)(FilterByButton)
end
return FilterByButton