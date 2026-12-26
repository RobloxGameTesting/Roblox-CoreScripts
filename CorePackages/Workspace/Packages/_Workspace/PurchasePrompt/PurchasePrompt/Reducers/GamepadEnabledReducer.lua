local UserInputService = game:GetService("UserInputService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Rodux = PurchasePromptDeps.Rodux

local SetGamepadEnabled = require(PurchasePrompt.Actions.SetGamepadEnabled)

local isXBoxOne = UserInputService:GetPlatform() == Enum.Platform.XBoxOne
	or UserInputService:GetPlatform() == Enum.Platform.PS4
	or UserInputService:GetPlatform() == Enum.Platform.PS5

local reducer = Rodux.createReducer(isXBoxOne, {
	[SetGamepadEnabled.name] = function(_, p)
		return p.enabled
	end,
})

return reducer