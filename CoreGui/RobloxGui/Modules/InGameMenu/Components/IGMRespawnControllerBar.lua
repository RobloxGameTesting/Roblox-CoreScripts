local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent
local IGMControllerBar2 = require(script.Parent.IGMControllerBar2)
local Constants = require(Package.Resources.Constants)
local withLocalization = require(Package.Localization.withLocalization)

local IGMRespawnControllerBar = Roact.PureComponent:extend("IGMRespawnControllerBar")

IGMRespawnControllerBar.validateProps = t.strictInterface({ inputType = t.string })

function IGMRespawnControllerBar:render()
	if self.props.inputType == Constants.InputType.Gamepad then
		return withLocalization({
			cancel = "CoreScripts.InGameMenu.ControllerBar.Cancel",
			respawn = "CoreScripts.InGameMenu.ControllerBar.Respawn",
		})(function(p)
			return Roact.createElement(IGMControllerBar2, {
				leftHint = {
					text = p.cancel,
					keyCode = Enum.KeyCode.ButtonB,
				},
				rightHints = {
					{
						text = p.respawn,
						keyCode = Enum.KeyCode.ButtonA,
					},
				},
			})
		end)
	end
	return nil
end

return IGMRespawnControllerBar