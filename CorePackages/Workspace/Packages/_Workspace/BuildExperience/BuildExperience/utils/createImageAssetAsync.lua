local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local AssetUserAuth = require(parent.DataHydration.AssetUserAuth)
local getAssetUserAuthStore = AssetUserAuth.getAssetUserAuthStore

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Debug = CreatorAgentChat.debug

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function cropToSquareAsync(url: string)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return AssetService:CreateEditableImageAsync(Content.fromUri(url))
		end)

		if not success or not result then
			reject(`Failed to create EditableImage: {tostring(result)}`)
			return
		end

		local size = result.Size
		local x = size.X
		local y = size.Y
		local x2 = math.min(x, y)
		local x3 = math.floor((x - x2) / 2)
		local y2 = math.floor((y - x2) / 2)

		local pixelsBuffer = result:ReadPixelsBuffer(Vector2.new(x3, y2), Vector2.new(x2, x2))
		result:Destroy()

		local value = x2 * x2 * 4
		local v = value + 54
		local buf = buffer.create(v)

		buffer.writeu8(buf, 0, 66)
		buffer.writeu8(buf, 1, 77)
		buffer.writeu32(buf, 2, v)
		buffer.writeu32(buf, 6, 0)
		buffer.writeu32(buf, 10, 54)

		buffer.writeu32(buf, 14, 40)
		buffer.writei32(buf, 18, x2)
		buffer.writei32(buf, 22, -x2)
		buffer.writeu16(buf, 26, 1)
		buffer.writeu16(buf, 28, 32)
		buffer.writeu32(buf, 30, 0)
		buffer.writeu32(buf, 34, value)
		buffer.writeu32(buf, 38, 2835)
		buffer.writeu32(buf, 42, 2835)
		buffer.writeu32(buf, 46, 0)
		buffer.writeu32(buf, 50, 0)

		for i = 0, x2 * x2 - 1 do
			local offset = i * 4
			local offset2 = i * 4 + 54
			local value2 = buffer.readu8(pixelsBuffer, offset)
			local value3 = buffer.readu8(pixelsBuffer, offset + 1)
			local value4 = buffer.readu8(pixelsBuffer, offset + 2)
			local value5 = buffer.readu8(pixelsBuffer, offset + 3)
			buffer.writeu8(buf, offset2, value4)
			buffer.writeu8(buf, offset2 + 1, value3)
			buffer.writeu8(buf, offset2 + 2, value2)
			buffer.writeu8(buf, offset2 + 3, value5)
		end

		resolve(buffer.tostring(buf))
	end)
end

local function createImageAssetAsync(url: string, displayName: string?, cropSquare: boolean?, options)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return Promise.reject("No local player")
	end

	local function getImageContent()
		if cropSquare then
			return cropToSquareAsync(url)
		end
		local fetched = fetch({
			method = "GET",
			url = url,
			analyticsKey = "build-experience.download-thumbnail",
			responseEncoding = "protobuf",
			decode = function(buf: buffer): buffer
				return buf
			end,
		})
		return asPromise(fetched):andThen(function(buf: buffer)
			return buffer.tostring(buf)
		end)
	end

	Debug.log("info", "create_image_asset starting", { cropSquare = cropSquare })

	return getImageContent()
		:andThen(function(p: string)
			local text = cropSquare and "image/bmp" or "image/png"
			local assetUserAuthStore = getAssetUserAuthStore()

			local v = { displayName = displayName or "Game Thumbnail" }
			if options and options.creatorType == "Group" then
				v.groupId = tostring(options.creatorTargetId)
			else
				v.userId = tostring(localPlayer.UserId)
			end

			return assetUserAuthStore.createImageAsset(p, text, v)
		end)
		:andThen(function(p)
			local assetUserAuthStore = getAssetUserAuthStore()
			return assetUserAuthStore.pollUntilDone(p)
		end)
		:andThen(function(p)
			if typeof(p) == "table" and p.status == "timed_out" then
				return Promise.reject("Operation did not complete in time")
			end
			local v = if p.status == "done" then p.operation else p
			local response = v.response or v
			Debug.log("info", "create_image_asset succeeded", { assetId = response.assetId })
			return { assetId = response.assetId }
		end)
end

return createImageAssetAsync