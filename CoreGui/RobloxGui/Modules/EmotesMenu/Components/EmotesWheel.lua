local ContextActionService = game:GetService("ContextActionService")
local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local GamepadService = game:GetService("GamepadService")
local VRService = game:GetService("VRService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions
local thunks = parent2.Thunks
local utility = parent2.Utility

local Constants = require(parent2.Constants)

local GetSegmentFromPosition = require(utility.GetSegmentFromPosition)

local EmotesButtons = require(parent.EmotesButtons)
local SlotNumbers = require(parent.SlotNumbers)
local WheelBackground = require(parent.WheelBackground)

local FocusSegment = require(actions.FocusSegment)
local HideMenu = require(actions.HideMenu)
local PlayEmote = require(thunks.PlayEmote)

local high = Enum.ContextActionPriority.High.Value

local EmotesWheel = Roact.PureComponent:extend("EmotesWheel")

local function getRandomAssetId(list) -- 2 equivalent calls inferred from this helper
	if #list == 0 then
		return
	end

	local randomValue = math.random(1, #list)
	return list[randomValue]
end

function EmotesWheel:bindActions()
	if self.actionsBound then
		return
	end

	local function selectEmote(_, _, p)
		local vector2 = Vector2.new(p.Position.X, p.Position.Y)

		if vector2.Magnitude < Constants.ThumbstickThreshold then
			return
		end

		local segment = GetSegmentFromPosition(vector2)
		if segment == self.props.emotesWheel.focusedSegmentIndex then
			return
		end

		if self.props.emotesPage.currentEmotes[segment] then
			self.props.focusSegment(segment)
		else
			self.props.focusSegment(0)
		end
	end

	ContextActionService:BindActionAtPriority(
		Constants.EmoteSelectionAction,
		selectEmote,
		false,
		high,
		Constants.SelectionThumbstick
	)

	local function playSelected(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			local focusedSegmentIndex = self.props.emotesWheel.focusedSegmentIndex
			local currentEmote = self.props.emotesPage.currentEmotes[focusedSegmentIndex]

			if not currentEmote then
				return
			end

			local list = self.props.emotesPage.emotesInfo[currentEmote]
			if not list then
				return
			end
			local randomAssetId = getRandomAssetId(list) -- inferred equivalent call
			self.props.playEmote(currentEmote, focusedSegmentIndex, randomAssetId)
		end
	end

	ContextActionService:BindActionAtPriority(
		Constants.PlaySelectedAction,
		playSelected,
		false,
		high,
		Constants.PlayEmoteButton
	)

	local function closeMenu(_, userInputState, _) -- 1 equivalent call inferred from this helper
		if userInputState == Enum.UserInputState.Begin then
			self.props.hideMenu()
		end
	end

	local list = {
		Constants.EmoteMenuCloseKey,
		Constants.EmoteMenuCloseButton,
		Constants.EmoteMenuCloseButtonSecondary,
	}

	ContextActionService:BindActionAtPriority(
		Constants.CloseMenuAction,
		closeMenu,
		false,
		high,
		unpack(list)
	)

	local function closeMenuNoSink(_, userInputState, _)
		closeMenu(nil, userInputState) -- inferred equivalent call

		return Enum.ContextActionResult.Pass
	end

	ContextActionService:BindActionAtPriority(
		Constants.LeaveMenuDontSinkInputAction,
		closeMenuNoSink,
		false,
		high,
		unpack(Constants.LeaveMenuNoSinkInputs)
	)

	local function activateEmoteByNumber(_, userInputState, input)
		if userInputState ~= Enum.UserInputState.Begin then
			return
		end

		local foundIndex

		for i, emoteSlotKey in ipairs(Constants.EmoteSlotKeys) do
			if emoteSlotKey == input.KeyCode then
				foundIndex = i
				break
			end
		end

		if not foundIndex then
			return
		end

		local currentEmote = self.props.emotesPage.currentEmotes[foundIndex]
		if not currentEmote then
			return
		end

		local list = self.props.emotesPage.emotesInfo[currentEmote]
		if not list then
			return
		end
		local randomAssetId = getRandomAssetId(list) -- inferred equivalent call
		self.props.playEmote(currentEmote, foundIndex, randomAssetId)
	end

	ContextActionService:BindActionAtPriority(
		Constants.ActivateEmoteSlotAction,
		activateEmoteByNumber,
		false,
		high,
		unpack(Constants.EmoteSlotKeys)
	)

	local function sinkInput(_, _, _)
		return Enum.ContextActionResult.Sink
	end

	ContextActionService:BindCoreActionAtPriority(
		Constants.VirtualCursorSinkAction,
		sinkInput,
		false,
		high,
		Enum.KeyCode.ButtonSelect
	)
	self.actionsBound = true
end

function EmotesWheel:unbindActions()
	if self.actionsBound then
		ContextActionService:UnbindAction(Constants.CloseMenuAction)
		ContextActionService:UnbindAction(Constants.EmoteSelectionAction)
		ContextActionService:UnbindAction(Constants.PlaySelectedAction)
		ContextActionService:UnbindAction(Constants.LeaveMenuDontSinkInputAction)
		ContextActionService:UnbindAction(Constants.ActivateEmoteSlotAction)
		ContextActionService:UnbindCoreAction(Constants.VirtualCursorSinkAction)

		self.actionsBound = false
	end
end

function EmotesWheel:addCursorOverride()
	if VRService.VREnabled then
		return
	end

	if self.isUsingGamepad and not self.isCursorHidden then
		MouseIconOverrideService.push(Constants.CursorOverrideName, Enum.OverrideMouseIconBehavior.ForceHide)

		GamepadService.GamepadCursorEnabled = false
		self.isCursorHidden = true
	end
end

function EmotesWheel:removeCursorOverride()
	if self.isCursorHidden then
		MouseIconOverrideService.pop(Constants.CursorOverrideName)

		self.isCursorHidden = false
	end
end

function EmotesWheel:connectListeners()
	self.inputTypeChangedListener = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
		if Constants.GamepadInputTypes[lastInputType] then
			self.isUsingGamepad = true

			if self.props.displayOptions.menuVisible then
				self:addCursorOverride()
			end
		else
			self.isUsingGamepad = false

			self:removeCursorOverride()
		end
	end)
end

function EmotesWheel:disconnectListeners()
	self.inputTypeChangedListener:Disconnect()
end

function EmotesWheel:didUpdate()
	if self.props.displayOptions.menuVisible then
		self:bindActions()

		self:addCursorOverride()
	else
		self:unbindActions()

		self:removeCursorOverride()
	end
end

function EmotesWheel:didMount()
	if self.props.displayOptions.menuVisible then
		self:bindActions()
	end

	self:connectListeners()
end

function EmotesWheel:willUnmount()
	self:unbindActions()

	self:disconnectListeners()
end

function EmotesWheel:render()
	return Roact.createElement("Frame", {
		Active = true,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = self.props.displayOptions.menuVisible,
	}, {
		MouseUnlock = Roact.createElement("TextButton", {
			Modal = true,
			Size = UDim2.new(0, 0, 0, 0),
			Text = "",
			Transparency = 1,
		}),

		Back = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, {
			Background = Roact.createElement(WheelBackground),
		}),

		Front = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, {
			EmotesButtons = Roact.createElement(EmotesButtons),
			SlotNumbers = Roact.createElement(SlotNumbers),
		}),
	})
end

local function mapStateToProps(data)
	return {
		displayOptions = data.displayOptions,
		emotesWheel = data.emotesWheel,
		emotesPage = data.emotesPage,
	}
end

local function mapDispatchToProps(callback)
	return {
		playEmote = function(currentEmote, index, randomAssetId)
			return callback(PlayEmote(currentEmote, index, randomAssetId))
		end,

		focusSegment = function(p)
			return callback(FocusSegment(p))
		end,

		hideMenu = function()
			return callback(HideMenu())
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(EmotesWheel)