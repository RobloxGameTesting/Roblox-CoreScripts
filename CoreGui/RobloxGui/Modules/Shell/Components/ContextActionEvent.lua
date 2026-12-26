local ContextActionService = game:GetService("ContextActionService")
local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local ContextActionEvent = Roact.Component:extend("ContextActionEvent")

function ContextActionEvent:render()
	return nil
end

function ContextActionEvent:didMount()
	if self.props.actionPriority then
		ContextActionService:BindCoreActionAtPriority(
			self.props.name,
			self.props.callback,
			false,
			2000 + self.props.actionPriority,
			unpack(self.props.binds)
		)
	else
		ContextActionService:BindCoreAction(self.props.name, self.props.callback, false, unpack(self.props.binds))
	end
end

function ContextActionEvent:didUpdate(p)
	if self.props.callback ~= p.callback or self.props.name ~= p.name then
		ContextActionService:UnbindCoreAction(p.name)
		if self.props.actionPriority then
			ContextActionService:BindCoreActionAtPriority(
				self.props.name,
				self.props.callback,
				false,
				2000 + self.props.actionPriority,
				unpack(self.props.binds)
			)
		else
			ContextActionService:BindCoreAction(self.props.name, self.props.callback, false, unpack(self.props.binds))
		end
	end
end

function ContextActionEvent:willUnmount()
	ContextActionService:UnbindCoreAction(self.props.name)
end

return ContextActionEvent