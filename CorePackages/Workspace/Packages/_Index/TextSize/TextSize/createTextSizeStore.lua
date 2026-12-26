local UserGameSettings = UserSettings():GetService("UserGameSettings")

local TextSize = script:FindFirstAncestor("TextSize")
local parent = TextSize.Parent
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

local function createTextSizeStore()
	local signal, fn = Signals.createSignal(Foundation.Utility.getTextSizeOffset() or 0)
	local preferredTextSizeChangedConnection = UserGameSettings:GetPropertyChangedSignal("PreferredTextSize")
		:Connect(function()
			fn(Foundation.Utility.getTextSizeOffset() or 0)
		end)

	return {
		getTextSizeOffset = signal,
		cleanup = function()
			if preferredTextSizeChangedConnection then
				preferredTextSizeChangedConnection:Disconnect()
				preferredTextSizeChangedConnection = nil
			end
		end,
	}
end
return createTextSizeStore