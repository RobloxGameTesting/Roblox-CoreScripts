local ContextActionService = game:GetService("ContextActionService")

local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent
local React = require(parent.React)

local SelectionInputs = require(script.Parent.SelectionInputs)

local current = 0

local function useCoreActionBind(data)
	local contextActionService = data.contextActionService or ContextActionService

	local ref = React.useRef(nil)
	if ref.current == nil then
		current += 1
		ref.current = current
	end
	local text = data.actionNamePrefix .. "_" .. tostring(ref.current)

	local enabled = data.enabled
	local active = data.active
	local inputs = data.inputs
	local onAction = data.onAction
	local shouldBind = data.shouldBind
	local rebindSignal = data.rebindSignal

	React.useEffect(
		function()
			if not enabled or not active then
				return
			end

			local function handler(_: string, p)
				return onAction(p)
			end

			local connection
			if shouldBind then
				local function refresh() -- 1 equivalent call inferred from this helper
					if shouldBind() then
						contextActionService:BindCoreAction(text, handler, false, table.unpack(inputs))
					else
						contextActionService:UnbindCoreAction(text)
					end
				end
				refresh() -- inferred equivalent call
				if rebindSignal then
					connection = rebindSignal:Connect(refresh)
				end
			else
				contextActionService:BindCoreAction(text, handler, false, table.unpack(inputs))
			end

			return function()
				if connection then
					connection:Disconnect()
				end
				contextActionService:UnbindCoreAction(text)
			end
		end,
		{
			enabled,
			active,
			inputs,
			onAction,
			shouldBind,
			rebindSignal,
			contextActionService,
			text,
		}
	)
end

return useCoreActionBind