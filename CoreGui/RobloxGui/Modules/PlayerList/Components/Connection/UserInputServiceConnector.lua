local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local ClosePlayerDropDown = require(parent2.Actions.ClosePlayerDropDown)
local SetIsUsingGamepad = require(parent2.Actions.SetIsUsingGamepad)

local EventConnection = require(script.Parent.EventConnection)

local UserInputServiceConnector = Roact.PureComponent:extend("UserInputServiceConnector")

function UserInputServiceConnector:render()
	return Roact.createFragment({
		InputBeganConnection = Roact.createElement(EventConnection, {
			event = UserInputService.InputBegan,
			callback = function(input, flag)
				if not self.props.playerDropdownVisible then
					return
				end
				if flag then
					return
				end
				local userInputType = input.UserInputType
				if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
					self.props.closePlayerDropDown()
				end
			end,
		}),

		LastInputTypeChangedConnection = Roact.createElement(EventConnection, {
			event = UserInputService.LastInputTypeChanged,
			callback = function(p)
				local result = p.Name:find("Gamepad")
				local isUsingGamepad = result ~= nil
				if isUsingGamepad == self.props.isUsingGamepad then
					return
				end
				self.props.setIsUsingGamepad(isUsingGamepad)
			end,
		}),
	})
end

local function mapStateToProps(props)
	return {
		playerDropdownVisible = props.playerDropDown.isVisible,
		isUsingGamepad = props.displayOptions.isUsingGamepad,
	}
end

local function mapDispatchToProps(callback)
	return {
		closePlayerDropDown = function()
			return callback(ClosePlayerDropDown())
		end,

		setIsUsingGamepad = function(isUsingGamepad)
			return callback(SetIsUsingGamepad(isUsingGamepad))
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(UserInputServiceConnector)