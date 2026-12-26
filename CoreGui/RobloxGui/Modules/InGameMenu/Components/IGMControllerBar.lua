local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local t = InGameMenuDependencies.t
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local UIBlox = require(CorePackages.Packages.UIBlox)
local ControllerBar = UIBlox.App.Bar.ControllerBar

local SetControllerBarHeight = require(script.Parent.Parent.Actions.SetControllerBarHeight)
local parent = script.Parent.Parent
local withLocalization = require(parent.Localization.withLocalization)

local Constants = require(script.Parent.Parent.Resources.Constants)

local IGMControllerBar = Roact.PureComponent:extend("IGMControllerBar")

local options = {
	cancel = "CoreScripts.InGameMenu.ControllerBar.Cancel",
	respawn = "CoreScripts.InGameMenu.ControllerBar.Respawn",
	openMoreMenu = "CoreScripts.InGameMenu.ControllerBar.OpenMoreMenu",
	closeMoreMenu = "CoreScripts.InGameMenu.ControllerBar.CloseMoreMenu",
	back = "CoreScripts.InGameMenu.ControllerBar.Back",
	respawnCharacter = "CoreScripts.InGameMenu.ControllerBar.RespawnCharacter",
	leave = "CoreScripts.InGameMenu.ControllerBar.Leave",
}

IGMControllerBar.validateProps = t.strictInterface({
	isMenuOpen = t.boolean,
	isMainPageMoreMenuOpen = t.boolean,
	currentPage = t.string,
	respawnDialogOpen = t.boolean,
	inputType = t.string,
	screenSize = t.Vector2,
	setControllerBarHeight = t.callback,
})

function IGMControllerBar:didMount()
	if self:getHints(options) then
		self.props.setControllerBarHeight(Constants.ControllerBarHeight)
	else
		self.props.setControllerBarHeight(0)
	end
end

function IGMControllerBar:didUpdate()
	if self:getHints(options) then
		self.props.setControllerBarHeight(Constants.ControllerBarHeight)
	else
		self.props.setControllerBarHeight(0)
	end
end

function IGMControllerBar:willUnmount()
	self.props.setControllerBarHeight(0)
end

function IGMControllerBar:getHints(data)
	if self.props.inputType == Constants.InputType.Gamepad then
		if self.props.respawnDialogOpen then
			return {
				leftHint = {
					text = data.cancel,
					keyCode = Enum.KeyCode.ButtonB,
				},
				rightHints = {
					{
						text = data.respawn,
						keyCode = Enum.KeyCode.ButtonA,
					},
				},
			}
		end
		if self.props.isMenuOpen and self.props.currentPage == "MainPage" then
			local moreMenu
			if not self.props.isMainPageMoreMenuOpen then
				moreMenu = data.openMoreMenu
			else
				moreMenu = data.closeMoreMenu
			end

			return {
				leftHint = {
					text = data.back,
					keyCode = Enum.KeyCode.ButtonB,
				},
				rightHints = {
					{
						text = moreMenu,
						keyCode = Enum.KeyCode.ButtonL3,
					},
					{
						text = data.respawnCharacter,
						keyCode = Enum.KeyCode.ButtonY,
					},
					{
						text = data.leave,
						keyCode = Enum.KeyCode.ButtonX,
					},
				},
			}
		end
	end

	return nil
end

function IGMControllerBar:render()
	return withLocalization(options)(function(data)
		local hints = self:getHints(data)
		if hints then
			return Roact.createElement(ControllerBar, hints)
		end
		return nil
	end)
end

local function mapStateToProps(data, _)
	return {
		isMenuOpen = data.isMenuOpen,
		isMainPageMoreMenuOpen = data.isMainPageMoreMenuOpen,
		currentPage = data.menuPage,
		respawnDialogOpen = data.respawn.dialogOpen,
		inputType = data.displayOptions.inputType,
		screenSize = data.screenSize,
	}
end

return RoactRodux.connect(mapStateToProps, function(callback)
	return {
		setControllerBarHeight = function(controllerBarHeight)
			callback(SetControllerBarHeight(controllerBarHeight))
		end,
	}
end)(IGMControllerBar)