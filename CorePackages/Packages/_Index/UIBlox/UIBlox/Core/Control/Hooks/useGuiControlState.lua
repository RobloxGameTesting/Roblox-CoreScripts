local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local ReactUtils = require(parent5.ReactUtils)
local useForwardRef = ReactUtils.useForwardRef
local ControlState = require(parent4.Core.Control.Enum.ControlState)
local ControlStateEvent = require(parent4.Core.Control.Enum.ControlStateEvent)

local createGuiControlStateTable = require(parent4.Core.Control.createGuiControlStateTable)

local function useGuiControlState(p, callback, current: boolean)
	local ref = React.useRef(ControlState.Initialize)
	local ref2 = React.useRef(current)

	local ref3 = React.useRef(false)

	local callback2 = React.useCallback(function(p, current)
		ref.current = current
		callback(p, current)
	end, { callback })

	local guiControlStateTable = React.useMemo(function()
		return createGuiControlStateTable(callback2)
	end, {})

	React.useEffect(function()
		guiControlStateTable:onStateChange(callback2)
	end, { callback2 })

	local callback3 = React.useCallback(function(data)
		local connections = {}
		if data then
			table.insert(
				connections,
				data.InputBegan:Connect(function(input)
					if not ref2.current then
						return nil
					end

					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
						or input.KeyCode == Enum.KeyCode.ButtonA
						or input.KeyCode == Enum.KeyCode.Return
					then
						guiControlStateTable.events[ControlStateEvent.PrimaryPressed]()
					end
				end)
			)

			table.insert(
				connections,
				data.InputEnded:Connect(function(input)
					if not ref2.current then
						return nil
					end
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						guiControlStateTable.events[ControlStateEvent.PrimaryReleasedHover]()
					elseif
						input.UserInputType == Enum.UserInputType.Touch
						or input.KeyCode == Enum.KeyCode.ButtonA
						or input.KeyCode == Enum.KeyCode.Return
					then
						guiControlStateTable.events[ControlStateEvent.PrimaryReleased]()
					end
				end)
			)

			table.insert(
				connections,
				data.SelectionGained:Connect(function()
					if not ref2.current then
						return nil
					end
					guiControlStateTable.events[ControlStateEvent.SelectionGained]()
				end)
			)

			table.insert(
				connections,
				data.SelectionLost:Connect(function()
					if not ref2.current then
						return nil
					end
					guiControlStateTable.events[ControlStateEvent.SelectionLost]()
				end)
			)

			table.insert(
				connections,
				data.MouseEnter:Connect(function()
					if not ref2.current then
						return nil
					end
					ref3.current = true
					guiControlStateTable.events[ControlStateEvent.PointerHover]()
				end)
			)

			table.insert(
				connections,
				data.MouseLeave:Connect(function()
					if not ref2.current then
						return nil
					end
					ref3.current = false
					guiControlStateTable.events[ControlStateEvent.PointerHoverEnd]()
				end)
			)
		end

		return function()
			for _, connection in ipairs(connections) do
				connection:Disconnect()
			end
		end
	end, { guiControlStateTable, ref3 })

	React.useEffect(function()
		ref2.current = current
	end, { current })

	return useForwardRef(p, callback3), guiControlStateTable
end

return useGuiControlState