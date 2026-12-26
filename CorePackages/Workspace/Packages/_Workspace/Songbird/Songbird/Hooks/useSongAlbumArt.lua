local Songbird = script:FindFirstAncestor("Songbird")

local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)

local tryLoadRbxthumbAsync = require(Songbird.Common.tryLoadRbxthumbAsync)

local useAsync = ReactUtils.useAsync
local useMemo = React.useMemo

local _ = {
	Icon = "Icon",
	Masthead = "Masthead",
}

local list = {
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_blue.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_green.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_magenta.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_orange.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_pink.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_purple.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_turquoise.png",
	"rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_yellow.png",
}

local vectors = {
	Icon = Vector2.new(420, 420),
	Masthead = Vector2.new(1440, 456),
}

local function getFallbackMusicThumbnail(text) -- 1 equivalent call inferred from this helper
	if text then
		local v = if typeof(text) == "string" then tonumber((text:match("(%d+)$"))) else text

		if v then
			return list[v % #list + 1]
		end
	end

	return "rbxasset://textures/ui/LuaApp/graphic/album_art_fallback_gray.png"
end

local function useSongAlbumArt(text, value: string?)
	local v = value or "Icon"

	local fallbackMusicThumbnail = useMemo(function()
		return getFallbackMusicThumbnail(text) -- inferred equivalent call
	end, { text })

	local async = useAsync(function(): string?
		if text then
			local vector = vectors[v]

			local text2 = `rbxthumb://type=Asset&id={text}&w={vector.X}&h={vector.Y}`
			local success = pcall(tryLoadRbxthumbAsync, text2)

			if success then
				return text2
			end
		end
		return nil
	end, { v, text })

	local value2 = useMemo(function()
		if async.status == "ok" and async.value then
			return async.value
		end
		return fallbackMusicThumbnail
	end, { async, fallbackMusicThumbnail })

	return {
		status = async.status,
		value = value2,
	}
end

return useSongAlbumArt