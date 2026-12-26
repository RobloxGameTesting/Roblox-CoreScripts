local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local UIBlox = dependencies.UIBlox
local Roact = dependencies.Roact
local memoize = dependencies.memoize
local TextService = dependencies.TextService
local withLocalization = dependencies.withLocalization

local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local SmallRadioButtonGroup = UIBlox.App.Cell.Small.SelectionGroup.SmallRadioButtonGroup
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local withStyle = UIBlox.Style.withStyle

local SocialLibraries = dependencies.SocialLibraries
local compose = SocialLibraries.RoduxTools.compose

local FriendsLandingAnalytics = require(FriendsLanding.FriendsLandingAnalytics)
local ButtonClickEvents = require(FriendsLanding.FriendsLandingAnalytics.ButtonClickEvents)

local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local makeFilterButtons = require(FriendsLanding.Friends.makeFilterButtons)
local filterStates = require(FriendsLanding.Friends.filterStates)

local navigationParamKeys = require(script.navigationParamKeys)

local InputHandlers = dependencies.InputHandlers
local FocusNavigationUtils = dependencies.FocusNavigationUtils
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local FriendsLandingFilter = Roact.PureComponent:extend("FriendsLandingFilter")

FriendsLandingFilter.defaultProps = {
	analytics = nil,
	navigation = nil,
}

function FriendsLandingFilter:init()
	local filter = self.props.filter
	self.state = { selectedValue = filter }

	function self.onClose()
		self.props.navigation.goBack()
	end

	self.focusEventHandlers = {
		[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				self.onClose()
				object:cancel()
			end),
		},
	}

	self.onApply = memoize(function(callback)
		return function()
			self.props.analytics:buttonClick(ButtonClickEvents.FriendFilterApply, {
				filter = self.state.selectedValue,
			})
			callback(self.state.selectedValue)
			self.onClose()
			if self.state.selectedValue == filterStates.Inactive then
				self.onFewestInteractionsSelection()()
			end
		end
	end)

	function self.setSelectedValue(selectedValue)
		self:setState({ selectedValue = selectedValue })
	end

	function self.onCurrentSelected(selectedValue): boolean
		return selectedValue == self.state.selectedValue
	end

	function self.getAlertPlacement(id, list, p: number, p2): UDim2
		local foundIndex = 0
		local text = ""

		for i, item in ipairs(list) do
			if item.id == id then
				foundIndex = i
				text = item.text
				break
			end
		end

		assert(foundIndex ~= 0, "getAlertPlacement expects alertFilterId to have an entry in filterButtons")

		local fontSize = p2.Header2.RelativeSize * p2.BaseSize

		local x = TextService:GetTextSize(text, fontSize, p2.Header2.Font, Vector2.new(10000, 10000)).X

		local xOffset = 24 + x + 12

		local yOffset = (foundIndex - 1) * 57

		yOffset += math.floor(28 - p / 2)

		return UDim2.fromOffset(xOffset, yOffset)
	end

	function self.showInactiveFilterOption()
		if self.props.navigation.getParam then
			return (self.props.navigation.getParam(navigationParamKeys.ShowInactiveFilterOption))
		end
		return nil
	end

	function self.onFewestInteractionsSelection()
		if self.props.navigation.getParam then
			return (self.props.navigation.getParam(navigationParamKeys.OnFewestInteractionsSelection))
		end
		return nil
	end
end

function FriendsLandingFilter:render()
	return withStyle(function(_)
		return withLocalization({
			apply = "CommonUI.Messages.Action.Apply",
			all = "Feature.Friends.Label.All",
			inactive = "Feature.Friends.Label.FewestInteractions",
			inExperience = "Feature.Friends.Label.InGame",
			online = "Common.Presence.Label.Online",
			offline = "Common.Presence.Label.Offline",
			filterBy = "Feature.Friends.Heading.FilterBy",
			upsellNew = "Feature.Catalog.Label.New",
		})(function(p)
			local filterButtons = makeFilterButtons(p, self.showInactiveFilterOption())
			local modal = Roact.createElement(PartialPageModal, {
				title = p.filterBy,
				screenSize = self.props.screenSize,
				onCloseClicked = self.onClose,
				marginSize = 0,
				buttonStackProps = {
					buttons = {
						{
							buttonType = ButtonType.PrimarySystem,
							props = {
								isDisabled = self.onCurrentSelected(self.props.filter),
								onActivated = self.onApply(self.props.setFilterKeys),
								text = p.apply,
							},
						},
					},
				},
			}, {
				ButtonContainer = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, #filterButtons * 58 + 20),
					BackgroundTransparency = 1,
				}, {
					RadioButtons = Roact.createElement(SmallRadioButtonGroup, {
						onActivated = self.setSelectedValue,
						selectedValue = self.state.selectedValue,
						items = filterButtons,
					}),
				}),
			})

			local element = Roact.createElement(FocusNavigableSurfaceWrapper, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
				isIsolated = true,
				customEventHandlers = self.focusEventHandlers,
			}, { Modal = modal })

			return element
		end)
	end)
end

return compose(
	FriendsLandingAnalytics.connect(function(analytics)
		return { analytics = analytics }
	end),
	FriendsLandingContext.connect(function(data, _)
		return {
			filter = data.filter,
			screenSize = data.screenSize,
			setFilterKeys = data.setFilterKeys,
		}
	end)
)(FriendsLandingFilter)