local Package = script.Parent.Parent
local ReactRoblox = require(Package.ReactRoblox)
local React = require(Package.React)

local NotificationModalBase = require(script.Parent.Components.NotificationModalBase)

local root
local v = {}

local function UpdateRoot(props) -- 2 equivalent calls inferred from this helper
	if v and v.ModalKey ~= props.ModalKey and v.Params and v.Params.CloseCallback then
		v.Params.CloseCallback()
	end

	v = props
	root:render(React.createElement(NotificationModalBase, props))
end

local function closeModal(modalKey: string) -- 1 equivalent call inferred from this helper
	if root and modalKey == v.ModalKey then
		UpdateRoot({}) -- inferred equivalent call
	end
end

local function openModal(modalKey: string, component, params): boolean
	if not root then
		local notificationModals = Instance.new("Folder")
		notificationModals.Name = "NotificationModals"
		notificationModals.Parent = game:GetService("CoreGui")
		root = ReactRoblox.createRoot(notificationModals)
	end

	UpdateRoot({ -- inferred equivalent call
		ModalKey = modalKey,
		Component = component,
		Params = params,
		CloseModal = function()
			closeModal(modalKey) -- inferred equivalent call
		end,
	})

	return true
end

return {
	OpenModal = openModal,
	CloseModal = closeModal,
}