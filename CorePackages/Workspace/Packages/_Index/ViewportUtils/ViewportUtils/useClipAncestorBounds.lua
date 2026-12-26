local ViewportUtils = script:FindFirstAncestor("ViewportUtils")
local parent = ViewportUtils.Parent
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local intersectBounds = require(script.Parent.intersectBounds)

local FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold = SharedFlags.FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold
local FIntLuaAppViewportBoundsScreenSizeThreshold = SharedFlags.FIntLuaAppViewportBoundsScreenSizeThreshold

local function getGuiAncestors(current)
	local parents = {}
	local parent = current.Parent
	while parent and parent ~= game and parent:IsA("GuiObject") do
		table.insert(parents, parent)
		parent = parent.Parent
	end
	return parents
end

local function computeBounds(guiAncestor) -- 1 equivalent call inferred from this helper
	local absolutePosition = guiAncestor.AbsolutePosition
	local absoluteSize = guiAncestor.AbsoluteSize
	return {
		min = absolutePosition,
		max = absolutePosition + absoluteSize,
	}
end

local function computeClipBounds(guiAncestors)
	local clipBounds
	for _, guiAncestor in guiAncestors do
		if guiAncestor.ClipsDescendants or guiAncestor:GetStyled("ClipsDescendants") == true then
			local bounds = computeBounds(guiAncestor) -- inferred equivalent call
			clipBounds = if clipBounds then intersectBounds(clipBounds, bounds) else bounds
		end
	end
	return clipBounds
end

local function useClipAncestorBounds(p)
	local state, setState = React.useState(nil)

	React.useEffect(function()
		local current = if p then p.current else nil
		if not current then
			setState(nil)
			return
		end

		local connections = {}
		local guiAncestors = {}
		local thread

		local function cancelPendingUpdate() -- 2 equivalent calls inferred from this helper
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end

		local function scheduleUpdateBounds() -- 2 equivalent calls inferred from this helper
			if thread then
				return
			end
			thread = task.defer(function()
				thread = nil
				setState(computeClipBounds(guiAncestors))
			end)
		end

		local function disconnectAncestorConnections()
			for _, connection in connections do
				if connection.Connected then
					connection:Disconnect()
				end
			end
			connections = {}
		end

		local function connectToAncestors()
			cancelPendingUpdate() -- inferred equivalent call
			disconnectAncestorConnections()

			guiAncestors = getGuiAncestors(current)
			setState(computeClipBounds(guiAncestors))

			for _, guiAncestor in guiAncestors do
				table.insert(
					connections,
					guiAncestor:GetPropertyChangedSignal("ClipsDescendants"):Connect(connectToAncestors)
				)

				table.insert(
					connections,
					guiAncestor:GetStyledPropertyChangedSignal("ClipsDescendants"):Connect(connectToAncestors)
				)

				if not guiAncestor.ClipsDescendants and guiAncestor:GetStyled("ClipsDescendants") ~= true then
					continue
				end

				local lastAbsolutePosition = guiAncestor.AbsolutePosition
				table.insert(
					connections,
					guiAncestor:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
						local absolutePosition = guiAncestor.AbsolutePosition

						local offset = absolutePosition - lastAbsolutePosition
						if
							FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold > math.abs(offset.X)
							and FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold > math.abs(offset.Y)
						then
							return
						end
						lastAbsolutePosition = absolutePosition
						scheduleUpdateBounds() -- inferred equivalent call
					end)
				)

				local lastAbsoluteSize = guiAncestor.AbsoluteSize
				table.insert(
					connections,
					guiAncestor:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
						local absoluteSize = guiAncestor.AbsoluteSize

						local vector = absoluteSize - lastAbsoluteSize
						if
							FIntLuaAppViewportBoundsScreenSizeThreshold > math.abs(vector.X)
							and FIntLuaAppViewportBoundsScreenSizeThreshold > math.abs(vector.Y)
						then
							return
						end
						lastAbsoluteSize = absoluteSize
						scheduleUpdateBounds() -- inferred equivalent call
					end)
				)
			end
		end

		connectToAncestors()

		local ancestryChangedConnection = current.AncestryChanged:Connect(function()
			connectToAncestors()
		end)

		return function()
			cancelPendingUpdate() -- inferred equivalent call
			ancestryChangedConnection:Disconnect()
			disconnectAncestorConnections()
		end
	end, { p })

	return state
end

return useClipAncestorBounds