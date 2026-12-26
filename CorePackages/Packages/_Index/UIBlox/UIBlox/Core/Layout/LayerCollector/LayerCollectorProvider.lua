local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local LayerCollectorContext = require(script.Parent.LayerCollectorContext)
local GuiService = game:GetService("GuiService")
local LayerCollectorProvider = Roact.PureComponent:extend("LayerCollectorProvider")

function LayerCollectorProvider:init()
	self.rootRef = Roact.createRef()
	self.state = {
		absoluteSize = Vector2.new(0, 0),
		insets = { top = 0, left = 0, bottom = 0, right = 0 },
	}
end

function LayerCollectorProvider:watchLayerCollector(screenGui)
	local absoluteSize = screenGui.AbsoluteSize
	local topLeftInset = Vector2.new(0, 0)
	local bottomRightInset = Vector2.new(0, 0)

	if screenGui:IsA("ScreenGui") then
		local success, result = pcall(function()
			return screenGui.IgnoreGuiInset
		end)
		if success and result then
			topLeftInset, bottomRightInset = GuiService:GetGuiInset()
		end
	end

	self:setState({
		absoluteSize = absoluteSize,
		insets = {
			top = topLeftInset.Y,
			left = topLeftInset.X,
			bottom = bottomRightInset.Y,
			right = bottomRightInset.X,
		},
	})

	self.absoluteSizeConnection = screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		absoluteSize = screenGui.AbsoluteSize
		self:setState({
			absoluteSize = absoluteSize,
			insets = {
				top = topLeftInset.Y,
				left = topLeftInset.X,
				bottom = bottomRightInset.Y,
				right = bottomRightInset.X,
			},
		})
	end)
end

function LayerCollectorProvider:didMount()
	local current = self.rootRef.current
	local layerCollector = current:FindFirstAncestorWhichIsA("LayerCollector")

	if layerCollector == nil then
		self.ancestryConnection = current.AncestryChanged:Connect(function()
			layerCollector = current:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector ~= nil then
				self.ancestryConnection:Disconnect()
				self.ancestryConnection = nil
				self:watchLayerCollector(layerCollector)
			end
		end)
	else
		self:watchLayerCollector(layerCollector)
	end
end

function LayerCollectorProvider:willUnmount()
	if self.ancestryConnection then
		self.ancestryConnection:Disconnect()
		self.ancestryConnection = nil
	end
	if self.absoluteSizeConnection then
		self.absoluteSizeConnection:Disconnect()
		self.absoluteSizeConnection = nil
	end
end

function LayerCollectorProvider:render()
	return Roact.createElement(LayerCollectorContext.Provider, {
		value = {
			absoluteSize = self.state.absoluteSize,
			insets = self.state.insets,
		},
	}, {
		LayerCollectorChildRef = Roact.createElement("Frame", {
			Visible = false,
			[Roact.Ref] = self.rootRef,
		}),
		Children = Roact.createFragment(self.props[Roact.Children]),
	})
end

return LayerCollectorProvider