local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local Otter = require(CorePackages.Packages.Otter)
local ReactFocusNavigation = require(CorePackages.Packages.ReactFocusNavigation)
local UIBlox = require(CorePackages.Packages.UIBlox)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)

local useLayoutValues = PlayerList.Common.useLayoutValues

local parent = script.Parent.Parent
local connection = parent.Connection
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues

local DropDownButton = require(script.Parent.DropDownButton)
local DropDownPlayerHeader = require(script.Parent.DropDownPlayerHeader)
local FriendDropDownButton = require(script.Parent.FriendDropDownButton)

local LocalPlayer = Players.LocalPlayer

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local onBlockButtonActivated = require(RobloxGui.Modules.Settings.onBlockButtonActivated)

local Images = UIBlox.App.ImageSet.Images

local isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled)

local parent2 = parent.Parent

local ClosePlayerDropDown = require(parent2.Actions.ClosePlayerDropDown)
local SetPlayerListVisibility = require(parent2.Actions.SetPlayerListVisibility)
local FFlagPlayerListReduceRerenders = require(parent2.Flags.FFlagPlayerListReduceRerenders)
local UnblockPlayer = require(parent2.Thunks.UnblockPlayer)
local RequestFriendship = require(parent2.Thunks.RequestFriendship)
local SetPlayerIsBlocked = require(parent2.Actions.SetPlayerIsBlocked)

local PlayerDropDown = Roact.PureComponent:extend("PlayerDropDown")

local FFlagStandardizeSafetyIcon = require(CorePackages.Workspace.Packages.SharedFlags).FFlagStandardizeSafetyIcon

PlayerDropDown.validateProps = t.strictInterface({
	contentsVisible = t.boolean,

	selectedPlayer = t.optional(t.instanceIsA("Player")),
	isVisible = t.boolean,
	playerRelationship = t.optional(t.strictInterface({
		isBlocked = t.boolean,
		friendStatus = t.enum(Enum.FriendStatus),
		isFollowing = t.boolean,
		isFollower = t.boolean,
	})),
	inspectMenuEnabled = t.boolean,
	isTenFootInterface = t.boolean,
	isUsingGamepad = t.optional(t.boolean),
	subjectToChinaPolicies = t.boolean,
	preferredTransparency = t.number,

	closeDropDown = t.callback,
	blockPlayerSuccess = t.callback,
	unblockPlayer = t.callback,
	requestFriendship = t.callback,
	setPlayerListVisibility = t.callback,

	focusGuiObject = t.optional(t.callback),
	focusedGuiObject = t.optional(t.instanceIsA("GuiObject")),

	layoutValues = t.optional(t.table),
})

local options = {
	dampingRatio = 1,
	frequency = 4,
}

function PlayerDropDown:init()
	self.state = {
		allVisible = false,
		contentVisible = false,
	}

	self.buttonsContainerRef = React.createRef()

	self.containerScale, self.updateContainerScale = Roact.createBinding(1)
	self.containerScaleMotor = Otter.createSingleMotor(0)
	self.containerScaleMotor:onStep(function(p)
		self.updateContainerScale(p)
	end)

	self.transparency, self.updateTransparency = Roact.createBinding(1)
	self.transparencyMotor = Otter.createSingleMotor(0)
	self.transparencyMotor:onStep(function(p)
		self.updateTransparency(p)
		if p < 0.5 and self.props.isVisible and self.props.contentsVisible then
			self:setState({ contentVisible = true })
		else
			self:setState({ contentVisible = false })
		end

		self:setState({
			allVisible = p < 1,
		})
	end)

	self.buttonTransparency, self.updateButtonTransparency = Roact.createBinding(1)
	self.buttonTransparencyMotor = Otter.createSingleMotor(0)
	self.buttonTransparencyMotor:onStep(function(p)
		self.updateButtonTransparency(p)
	end)
end

function PlayerDropDown:createFriendButton(playerRelationship)
	local selectedPlayer = self.props.selectedPlayer
	return Roact.createElement(FriendDropDownButton, {
		layoutOrder = 1,
		playerRelationship = playerRelationship,
		selectedPlayer = selectedPlayer,
		dropDownOpen = self.props.isVisible,
		requestFriendship = self.props.requestFriendship,
		contentVisible = self.state.contentVisible,
		isUsingGamepad = self.props.isUsingGamepad,
	})
end

function PlayerDropDown:createBlockButton(playerRelationship)
	local selectedPlayer = self.props.selectedPlayer
	local formatted = RobloxTranslator:FormatByKey("InGame.PlayerDropDown.Block")
	local formatted2 = RobloxTranslator:FormatByKey("InGame.PlayerDropDown.UnBlock")
	local iconsactionsblock = Images["icons/actions/block"]

	return Roact.createElement(DropDownButton, {
		contentVisible = self.state.contentVisible,
		buttonTransparency = self.buttonTransparency,
		layoutOrder = 4,
		text = playerRelationship.isBlocked and formatted2 or formatted,
		icon = iconsactionsblock,
		lastButton = false,
		forceShowOptions = false,
		onActivated = function()
			if playerRelationship.isBlocked then
				self.props.unblockPlayer(selectedPlayer)
			else
				onBlockButtonActivated(selectedPlayer, nil, self.__componentName, {
					onBlockingSuccess = function()
						self.props.blockPlayerSuccess(selectedPlayer)
					end,
					onBlockingModalClose = function()
						if self.props.isUsingGamepad then
							self.props.focusGuiObject(self.buttonsContainerRef.current)
						end
					end,
				})
			end
		end,
	})
end

function PlayerDropDown:createReportButton()
	local selectedPlayer = self.props.selectedPlayer

	local icon = FFlagStandardizeSafetyIcon and "Flag" or Images["icons/actions/feedback"]

	return Roact.createElement(DropDownButton, {
		contentVisible = self.state.contentVisible,
		buttonTransparency = self.buttonTransparency,
		layoutOrder = 5,
		text = RobloxTranslator:FormatByKey("InGame.PlayerDropDown.Report"),
		icon = icon,
		lastButton = true,
		forceShowOptions = false,
		onActivated = function()
			if isNewInGameMenuEnabled() then
				local InGameMenuInit = require(RobloxGui.Modules.InGameMenuInit)
				InGameMenuInit.openReportDialog(selectedPlayer, self.__componentName)
			else
				local ReportAbuseMenuContainerPage = require(RobloxGui.Modules.Settings.Pages.ReportAbuseMenuContainerPage)
				ReportAbuseMenuContainerPage:ReportPlayer(selectedPlayer, self.__componentName)
				self.props.closeDropDown()
			end
		end,
	})
end

function PlayerDropDown:createInspectButton()
	local selectedPlayer = self.props.selectedPlayer
	local iconsactionszoomIn = Images["icons/actions/zoomIn"]

	return Roact.createElement(DropDownButton, {
		contentVisible = self.state.contentVisible,
		buttonTransparency = self.buttonTransparency,
		layoutOrder = 3,
		text = RobloxTranslator:FormatByKey("InGame.PlayerDropDown.Examine"),
		icon = iconsactionszoomIn,
		lastButton = selectedPlayer == LocalPlayer,
		forceShowOptions = false,
		onActivated = function()
			GuiService:InspectPlayerFromUserIdWithCtx(selectedPlayer.UserId, "leaderBoard")
			self.props.closeDropDown()
			self.props.setPlayerListVisibility(false)
		end,
	})
end

function PlayerDropDown:render()
	return WithLayoutValues(function(props)
		props = self.props.layoutValues

		local selectedPlayer = self.props.selectedPlayer

		if not selectedPlayer or self.props.isTenFootInterface then
			return nil
		end

		local children = ({})

		children.UIScale = Roact.createElement("UIScale", { Scale = self.containerScale })

		children.UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, props.DropDownButtonPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		children.PlayerHeader = Roact.createElement(DropDownPlayerHeader, {
			player = self.props.selectedPlayer,
			contentVisible = self.state.contentVisible,
			transparency = self.transparency,
		})

		local sum = 4 * props.DropDownButtonSizeY + props.DropDownHeaderSizeY
		local yOffset = props.DropDownButtonPadding + props.DropDownHeaderSizeY

		local playerRelationship = self.props.playerRelationship
		if selectedPlayer ~= LocalPlayer then
			if not playerRelationship.isBlocked then
				children.FriendButton = self:createFriendButton(playerRelationship)
				yOffset = yOffset + props.DropDownButtonPadding + props.DropDownButtonSizeY
			end

			children.BlockButton = self:createBlockButton(playerRelationship)
			yOffset = yOffset + props.DropDownButtonPadding + props.DropDownButtonSizeY

			children.ReportButton = self:createReportButton()
			yOffset = yOffset + props.DropDownButtonPadding + props.DropDownButtonSizeY
		end

		if self.props.inspectMenuEnabled then
			children.InspectButton = self:createInspectButton()
			yOffset = yOffset + props.DropDownButtonPadding + props.DropDownButtonSizeY
		end

		yOffset -= props.DropDownButtonPadding

		return Roact.createElement("ImageButton", {
			LayoutOrder = self.props.layoutOrder,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Selectable = false,
			Modal = false,
			Visible = self.state.allVisible,
			AutoButtonColor = false,
			Active = self.props.isVisible,
			Image = "",
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			[Roact.Event.Activated] = self.props.closeDropDown,
			[Roact.Ref] = self.imageButtonRef,
		}, {
			Container = Roact.createElement("Frame", {
				LayoutOrder = self.props.layoutOrder,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0.5, -sum / 2),
				Size = UDim2.new(0, props.PlayerDropDownSizeXMobile, 0, yOffset),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				[Roact.Ref] = self.buttonsContainerRef,
			}, children),
		})
	end)
end

function PlayerDropDown:getScale(): number
	if self.props.isVisible and self.props.contentsVisible then
		return 1
	end
	return 1.25
end

function PlayerDropDown:getTransparency(): number
	if self.props.isVisible and self.props.contentsVisible then
		return 0
	end
	return 1
end

function PlayerDropDown:getButtonTransparency()
	if self.props.isVisible and self.props.contentsVisible then
		return self.props.preferredTransparency * 0.3
	end
	return 1
end

function PlayerDropDown:didUpdate(_, p)
	self.containerScaleMotor:setGoal(Otter.spring(self:getScale(), options))
	self.transparencyMotor:setGoal(Otter.spring(self:getTransparency(), options))
	self.buttonTransparencyMotor:setGoal(Otter.spring(self:getButtonTransparency(), options))

	if
		self.props.isUsingGamepad
		and (p.contentVisible ~= self.state.contentVisible or not self.props.focusedGuiObject)
		and self.state.contentVisible
		and self.buttonsContainerRef.current
	then
		self.props.focusGuiObject(self.buttonsContainerRef.current)
	end
end

function PlayerDropDown:didMount() end

function PlayerDropDown:willUnmount()
	self.transparencyMotor:destroy()
	self.containerScaleMotor:destroy()
	self.buttonTransparencyMotor:destroy()

	self.transparencyMotor = nil
	self.containerScaleMotor = nil
	self.buttonTransparencyMotor = nil
end

local function mapStateToProps(data)
	local selectedPlayer = data.playerDropDown.selectedPlayer

	return {
		selectedPlayer = selectedPlayer,
		isVisible = data.playerDropDown.isVisible and data.displayOptions.isVisible,
		playerRelationship = selectedPlayer and data.playerRelationship[selectedPlayer.UserId],
		inspectMenuEnabled = data.displayOptions.inspectMenuEnabled,
		isTenFootInterface = data.displayOptions.isTenFootInterface,
		isUsingGamepad = data.displayOptions.isUsingGamepad,
		subjectToChinaPolicies = data.displayOptions.subjectToChinaPolicies,
		preferredTransparency = data.settings.preferredTransparency,
	}
end

local function mapDispatchToProps(callback)
	return {
		closeDropDown = function()
			return callback(ClosePlayerDropDown())
		end,

		setPlayerListVisibility = function(playerListVisibility)
			return callback(SetPlayerListVisibility(playerListVisibility))
		end,

		blockPlayerSuccess = function(selectedPlayer)
			callback(SetPlayerIsBlocked(selectedPlayer, true))
		end,

		unblockPlayer = function(selectedPlayer)
			return callback(UnblockPlayer(selectedPlayer))
		end,

		requestFriendship = function(p, _)
			return callback(RequestFriendship(p))
		end,
	}
end

local function PlayerDropDownWrapper(player)
	local layoutValues = useLayoutValues()

	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local focusedGuiObject = ReactFocusNavigation.useFocusedGuiObject()

	return Roact.createElement(PlayerDropDown, Cryo.Dictionary.join(player, {
		focusGuiObject = focusGuiObject,
		focusedGuiObject = focusedGuiObject,
		layoutValues = layoutValues,
	}))
end

if FFlagPlayerListReduceRerenders then
	return React.memo(RoactRodux.connect(mapStateToProps, mapDispatchToProps)(PlayerDropDownWrapper))
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(PlayerDropDownWrapper)