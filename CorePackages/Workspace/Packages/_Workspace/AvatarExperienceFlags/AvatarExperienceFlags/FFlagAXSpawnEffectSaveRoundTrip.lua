local defineFastFlag = game:DefineFastFlag("AXSpawnEffectSaveRoundTrip", false)

local flag = Enum.AvatarAssetType:FromValue(97) ~= nil

return defineFastFlag and flag