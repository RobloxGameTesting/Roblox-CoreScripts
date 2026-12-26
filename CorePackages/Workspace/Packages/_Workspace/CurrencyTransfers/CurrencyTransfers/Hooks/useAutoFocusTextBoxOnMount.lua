local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)

local function useAutoFocusTextBoxOnMount(callback, value: number?)
	local ref = React.useRef(false)

	return React.useCallback(function(textBox)
		if callback then
			callback(textBox)
		end

		if textBox and not ref.current then
			ref.current = true
			task.spawn(function()
				task.wait(value or 0.05)
				if textBox and textBox.Parent then
					textBox:CaptureFocus()
				end
			end)
		end
	end, { callback, value })
end

return useAutoFocusTextBoxOnMount