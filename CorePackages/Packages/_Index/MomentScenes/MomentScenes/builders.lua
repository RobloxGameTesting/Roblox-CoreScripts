local Types = require(script.Parent.Types)
local AvatarMoment = require(script.Parent.Builders.AvatarMoment)
local Snapshot3D = require(script.Parent.Builders.Snapshot3D)
local Flags = require(script.Parent.Builders.Snapshot3D.Flags)

local Builders = { AvatarMoment = AvatarMoment }

if
	Flags.MomentScenesSnapshot3D
	and Flags.CaptureServiceGetScreenshotCaptureObject
	and Flags.CaptureServiceScene3DSnapshot
then
	Builders.Snapshot3D = Snapshot3D
end

return table.freeze(Builders)