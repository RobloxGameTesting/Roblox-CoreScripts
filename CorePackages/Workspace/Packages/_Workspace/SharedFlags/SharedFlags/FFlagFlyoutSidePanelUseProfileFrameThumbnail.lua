local GetFFlagProfileFrameThumbnailEnabled = require(script.Parent.GetFFlagProfileFrameThumbnailEnabled)

local defineFastFlag = game:DefineFastFlag("FlyoutSidePanelUseProfileFrameThumbnail", false)

return defineFastFlag and GetFFlagProfileFrameThumbnailEnabled()