local MockGuiService = {}
MockGuiService.__index = MockGuiService

function MockGuiService.new()
	local bindableEvent = Instance.new("BindableEvent")

	local self = {
		broadcasts = {},
		NativeClose = {
			Connect = function(_, onEvent)
				return bindableEvent.Event:Connect(onEvent)
			end,
		},
		MenuIsOpen = false,
		openedMenus = {},
	}
	setmetatable(self, { __index = MockGuiService })
	return self
end

function MockGuiService:SetMenuIsOpen(flag, p)
	if flag then
		table.insert(self.openedMenus, p)
	else
		local index = table.find(self.openedMenus, p)
		if index then
			table.remove(self.openedMenus, index)
		end
	end

	self.MenuIsOpen = #self.openedMenus > 0
end

function MockGuiService.BroadcastNotification(p, data, notification)
	table.insert(p.broadcasts, {
		data = data,
		notification = notification,
	})
end

function MockGuiService:GetNotificationTypeList()
	return { NATIVE_EXIT = 35, RESTART_APP = 41 }
end

return MockGuiService