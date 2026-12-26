local Players = game:GetService("Players")

local function sendMediaGalleryFullscreenEvent(
	object,
	p: string,
	p2: string,
	placeId: string?,
	universeId: string?,
	selectedIndex: number?,
	isVideo: boolean?
)
	local localPlayer = Players.LocalPlayer
	object:setRBXEventStream(p, p2, {
		uid = if localPlayer then tostring(localPlayer.UserId) else "",
		placeId = placeId,
		universeId = universeId,
		selectedIndex = selectedIndex,
		isVideo = isVideo,
	})
end

return sendMediaGalleryFullscreenEvent