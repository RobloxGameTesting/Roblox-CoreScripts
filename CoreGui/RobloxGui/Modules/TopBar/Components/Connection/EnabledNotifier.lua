local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent.Parent.Parent
local FFlagTopBarDeprecateDisplayOptionsRodux = require(parent.Flags.FFlagTopBarDeprecateDisplayOptionsRodux)

if FFlagTopBarDeprecateDisplayOptionsRodux then
	return nil
end

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ChatSelector = require(RobloxGui.Modules.ChatSelector)
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local BackpackScript = if not FFlagEnableNewBackpack then require(RobloxGui.Modules.BackpackScript) else nil
local EmotesMenuMaster = require(RobloxGui.Modules.EmotesMenu.EmotesMenuMaster)
local PlayerListManager = require(RobloxGui.Modules.PlayerList.PlayerListManager)

local CoreGuiCEnabledNotifieronnector = Roact.PureComponent:extend("CoreGuiCEnabledNotifieronnector")

CoreGuiCEnabledNotifieronnector.validateProps = t.strictInterface({ topBarEnabled = t.boolean })

function CoreGuiCEnabledNotifieronnector:notifyEnabled()
	PlayerListManager:SetTopBarEnabled(self.props.topBarEnabled)
	ChatSelector:TopbarEnabledChanged(self.props.topBarEnabled)
	if not FFlagEnableNewBackpack and BackpackScript then
		BackpackScript:TopbarEnabledChanged(self.props.topBarEnabled)
	end
	EmotesMenuMaster:setTopBarEnabled(self.props.topBarEnabled)
end

function CoreGuiCEnabledNotifieronnector:didMount()
	self:notifyEnabled()
end

function CoreGuiCEnabledNotifieronnector:render()
	return nil
end

function CoreGuiCEnabledNotifieronnector:didUpdate(p, _)
	if self.props.topBarEnabled ~= p.topBarEnabled then
		self:notifyEnabled()
	end
end

local function mapStateToProps(props)
	return { topBarEnabled = props.displayOptions.topbarEnabled }
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, nil)(CoreGuiCEnabledNotifieronnector)