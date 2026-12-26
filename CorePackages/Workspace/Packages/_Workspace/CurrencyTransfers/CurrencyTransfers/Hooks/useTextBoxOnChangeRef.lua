local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local GetFFlagCurrencyTransferFixTextBoxInput = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFixTextBoxInput)

local function useTextBoxOnChangeRef(callback, callback2)
	local ref = React.useRef(nil)

	local ref2 = React.useRef(false)

	return React.useCallback(function(textBox)
		if ref.current then
			for _, connection in ipairs(ref.current) do
				connection:Disconnect()
			end
			ref.current = nil
		end

		if textBox then
			local current = {}
			table.insert(
				current,
				textBox:GetPropertyChangedSignal("Text"):Connect(function()
					local text = textBox.Text
					local text2 = text:gsub("%D", "")
					if text2 ~= text then
						textBox.Text = text2
					end

					if GetFFlagCurrencyTransferFixTextBoxInput() and ref2.current and text2 == "" then
						return
					end

					callback(tonumber(text2))
				end)
			)

			if callback2 then
				table.insert(
					current,
					textBox.Focused:Connect(function()
						if GetFFlagCurrencyTransferFixTextBoxInput() then
							textBox.CursorPosition = #textBox.Text + 1
							ref2.current = true
							task.delay(0.1, function()
								ref2.current = false
							end)
						end
						callback2(true, false)
					end)
				)

				table.insert(
					current,
					textBox.FocusLost:Connect(function(enterPressed: boolean)
						callback2(false, enterPressed)
					end)
				)
			end

			ref.current = current
		end
	end, { callback, callback2 })
end

return useTextBoxOnChangeRef