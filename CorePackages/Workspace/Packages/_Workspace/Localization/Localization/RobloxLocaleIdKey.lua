local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent
local Symbol = require(parent.AppCommonLib).Symbol

return Symbol.named("RobloxLocaleId")