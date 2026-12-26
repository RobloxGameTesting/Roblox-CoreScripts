local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local Roact = require(parent.Roact)

local rect = Rect.new(1, 0, 2, 3)

local LoadingBar = Roact.Component:extend("LoadingBar")

function LoadingBar:init()
	self.barRef = Roact.createRef()
end

function LoadingBar:render()
	local zIndex = self.props.ZIndex

	return Roact.createElement("ImageLabel", {
		Image = "rbxasset://textures/ui/LuaApp/9-slice/gr-loading-indicator.png",
		ScaleType = "Slice",
		SliceCenter = rect,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		[Roact.Ref] = self.barRef,
	})
end

function LoadingBar:didMount()
	self.connection = RunService.RenderStepped:Connect(function()
		local distributedGameTime = Workspace.DistributedGameTime
		local current = self.barRef.current

		local v = (1 - math.cos(2 * distributedGameTime * math.rad(288))) * 7.5
		current.Size = UDim2.new(0, v + 4, 0, 4)

		local v2 = math.cos(distributedGameTime * math.rad(288)) * 40
		current.Position = UDim2.new(0.5, v2 - v / 2 - 2, 0.5, 0)
	end)
end

function LoadingBar:willUnmount()
	self.connection:Disconnect()
end

return LoadingBar