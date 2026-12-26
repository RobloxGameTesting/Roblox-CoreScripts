local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CaptureNotification = require(RobloxGui.Modules.CaptureNotification)
local shouldSaveScreenshotToAlbum = require(RobloxGui.Modules.shouldSaveScreenshotToAlbum)

local class = {}
class.__index = class

function class.new()
	local self = {}
	setmetatable(self, class)
	self.init = false
	self.captureEvent = Instance.new("BindableEvent")
	self.permissionEvent = Instance.new("BindableEvent")
	if shouldSaveScreenshotToAlbum() then
		self.captureNotification = Roact.createElement(CaptureNotification, {
			permissionEvent = self.permissionEvent,
		})
	end

	return self
end

function class:Start()
	if self.init then
		return
	end

	self.init = true
	if shouldSaveScreenshotToAlbum() then
		self.captureNotificationInstance = Roact.mount(
			self.captureNotification,
			CoreGui,
			"RobloxCaptureNotificationGui"
		)
	end
end

local object = class.new()

function class:DismissNotification()
	if not self.init then
		object:Start()
	elseif shouldSaveScreenshotToAlbum() then
		Roact.update(
			self.captureNotificationInstance,
			Roact.createElement(CaptureNotification, {
				permissionEvent = self.permissionEvent,
				forceDismissToast = {
					onDismissed = function()
						Roact.update(
							self.captureNotificationInstance,
							Roact.createElement(CaptureNotification, {
								permissionEvent = self.permissionEvent,
								forceDismissToast = nil,
							})
						)
					end,
				},
			})
		)
	end
end

function class:ShowPermissionToast()
	if not self.init then
		object:Start()
	end
	self.permissionEvent:Fire()
end

function class:Capture()
	self:DismissNotification()
	self.captureEvent:Fire()
end

return object