local Package = script.Parent.Parent.Parent.Parent
local t = require(Package.t)
local Roact = require(Package.Roact)

local OnRootedListener = Roact.Component:extend("OnRootedListener")
OnRootedListener.validateProps = t.strictInterface({ onRooted = t.callback })

function OnRootedListener:init()
	function self.onAncestryChanged(instance)
		if instance:IsDescendantOf(game) then
			self.props.onRooted(instance)
		end
	end
end

function OnRootedListener:render()
	return Roact.createElement("Folder", { [Roact.Event.AncestryChanged] = self.onAncestryChanged })
end

return OnRootedListener