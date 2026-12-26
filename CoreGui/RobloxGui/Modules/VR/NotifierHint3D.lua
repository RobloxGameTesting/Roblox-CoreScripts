local NotifierHint3D = {}

local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local imageLabel = Create("ImageLabel")(
	{
		Name = "NotificationObject",

		Position = UDim2.new(0.5, -860, 1, -301),
		Size = UDim2.new(0, 1700, 0, 1000),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/VR/notifier_glow.png",
		ImageTransparency = 0,
		BorderSizePixel = 0,
	}
)
NotifierHint3D.DEFAULT_DURATION = 5

local function CreateNotificationEffect()
	local notificationEffect = {}

	local renderSteppedConnection

	function notificationEffect:Init(p: number)
		local startTime = tick()
		local sum = startTime + p

		if renderSteppedConnection then
			renderSteppedConnection:disconnect()
			renderSteppedConnection = nil
		end
		renderSteppedConnection = RunService.RenderStepped:connect(function()
			local now = tick()
			if now >= sum then
				self:Cancel()
				return
			end
			imageLabel.Parent = RobloxGui
			local v = math.sin((tick() - startTime) * 2.5 + math.pi / 2)

			v = (v + 1) / 2

			imageLabel.ImageTransparency = v * 0.5 + 0.5
		end)
	end

	function notificationEffect:Cancel()
		if renderSteppedConnection then
			renderSteppedConnection:disconnect()
			renderSteppedConnection = nil
		end
		imageLabel.Parent = nil
	end

	return notificationEffect
end

local notificationEffect = CreateNotificationEffect()

function NotifierHint3D:BeginNotification(p)
	self:CancelNotification()
	notificationEffect:Init(p or self.DEFAULT_DURATION)
end

function NotifierHint3D:CancelNotification()
	notificationEffect:Cancel()
end

return NotifierHint3D