local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local RenderStep = Roact.Component:extend("RenderStep")

function RenderStep:render()
	return nil
end

function RenderStep:didMount()
	RunService:BindToRenderStep(self.props.name, self.props.priority, self.props.callback)
end

function RenderStep:didUpdate(p)
	if self.props.callback ~= p.callback or self.props.name ~= p.name then
		RunService:UnbindFromRenderStep(p.name)
		RunService:BindToRenderStep(self.props.name, self.props.priority, self.props.callback)
	end
end

function RenderStep:willUnmount()
	RunService:UnbindFromRenderStep(self.props.name)
end

return RenderStep