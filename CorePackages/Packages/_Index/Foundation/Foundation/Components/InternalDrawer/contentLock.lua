local function lock(button, button2, scrollingFrame)
	local actives = {}
	local connections = {}
	local flag = false

	local byButton = {}

	local function writeLocked(button) -- 2 equivalent calls inferred from this helper
		if not button.Active then
			return
		end
		byButton[button] = false
		button.Active = false
	end

	local function suppress(button)
		if actives[button] ~= nil then
			return
		end
		actives[button] = button.Active
		table.insert(
			connections,
			button:GetPropertyChangedSignal("Active"):Connect(function()
				if byButton[button] == button.Active then
					byButton[button] = nil
					return
				end
				actives[button] = button.Active
				if not flag and button.Active then
					writeLocked(button) -- inferred equivalent call
				end
			end)
		)

		table.insert(
			connections,
			button:GetPropertyChangedSignal("Interactable"):Connect(function()
				actives[button] = button.Interactable
			end)
		)
		writeLocked(button) -- inferred equivalent call
	end

	local parent = if scrollingFrame ~= nil and scrollingFrame.Parent ~= button then scrollingFrame.Parent else nil

	if button ~= nil then
		if button:IsA("GuiButton") then
			suppress(button)
		end
		for _, button3 in button:GetDescendants() do
			if button3:IsA("GuiButton") and button3 ~= parent then
				suppress(button3)
			end
		end
		table.insert(
			connections,
			button.DescendantAdded:Connect(function(button)
				if button:IsA("GuiButton") and button ~= parent then
					suppress(button)
				end
			end)
		)
	end

	if button2 ~= nil and button2:IsA("GuiButton") then
		suppress(button2)
	end

	local scrollingEnabled = if scrollingFrame ~= nil then scrollingFrame.ScrollingEnabled else nil
	if scrollingFrame ~= nil then
		scrollingFrame.ScrollingEnabled = false
	end

	return function()
		flag = true
		for _, connection in connections do
			connection:Disconnect()
		end
		for k, active in actives do
			if k.Parent ~= nil then
				k.Active = active
			end
		end
		table.clear(actives)
		if scrollingFrame ~= nil and scrollingFrame.Parent ~= nil and scrollingEnabled ~= nil then
			scrollingFrame.ScrollingEnabled = scrollingEnabled
		end
	end
end

return { lock = lock }