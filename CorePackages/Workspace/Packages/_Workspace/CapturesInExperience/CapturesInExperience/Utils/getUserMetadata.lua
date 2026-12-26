local parent = script.Parent.Parent
local parent2 = parent.Parent

local GuiService = game:GetService("GuiService")

local AvatarIdentification = require(parent2.AvatarIdentification).AvatarIdentification
local Dash = require(parent2.Dash)

local getAvatarAssets = require(parent.Utils.getAvatarAssets)

local defineFastInt = game:DefineFastInt("CaptureMetadataGetAvatarsTimeoutMs", 150)
local defineFastInt2 = game:DefineFastInt("CaptureMetadataMaxAvatars", 5)

local maxDistance = game:DefineFastInt("CaptureMetadataMinAvatarBoundingBoxPixels", 200)
local defineFastInt3 = game:DefineFastInt("CaptureMetadataMinHitRatePercentage", 50)

local function getViewportSize() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return
	end

	return currentCamera.ViewportSize
end

local round = math.round
local function vec2ToTable(vector) -- 2 equivalent calls inferred from this helper
	return { x = round(vector.X), y = round(vector.Y) }
end

return function()
	local viewportSize = getViewportSize() -- inferred equivalent call
	if not viewportSize then
		return {}
	end

	local v = defineFastInt / 1000
	local visibleAvatars = AvatarIdentification.getVisibleAvatars(true, v)
	visibleAvatars = Dash.values(visibleAvatars)

	local rawScreenScale = GuiService:GetRawScreenScale()
	for _, visibleAvatar in visibleAvatars do
		visibleAvatar.boundingBox.min = visibleAvatar.boundingBox.min * viewportSize * rawScreenScale
		visibleAvatar.boundingBox.max = visibleAvatar.boundingBox.max * viewportSize * rawScreenScale
	end

	table.sort(visibleAvatars, function(a, b): boolean
		local distance = (a.boundingBox.max - a.boundingBox.min).Magnitude
		local distance2 = (b.boundingBox.max - b.boundingBox.min).Magnitude
		return distance > distance2
	end)

	local count = 0
	local result = {}

	for _, visibleAvatar in visibleAvatars do
		if count >= defineFastInt2 then
			break
		end
		count += 1

		local hitRate = visibleAvatar.hitRate
		if hitRate < defineFastInt3 / 100 then
			continue
		end

		local distance = (visibleAvatar.boundingBox.max - visibleAvatar.boundingBox.min).Magnitude
		if distance < maxDistance then
			break
		end

		local player = visibleAvatar.player
		local avatarAssets = getAvatarAssets(player.Character)
		result[player.UserId] = {
			avatarItems = avatarAssets,
			boundingBox = {
				min = vec2ToTable(visibleAvatar.boundingBox.min), -- inferred equivalent call
				max = vec2ToTable(visibleAvatar.boundingBox.max), -- inferred equivalent call
			},
		}
	end

	return result
end