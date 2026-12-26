local parent = script:FindFirstAncestor("CurrencyTransfers").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

return game:DefineFastFlag("CurrencyTransferUseProfileFrameThumbnail", false) and GetFFlagProfileFrameThumbnailEnabled()