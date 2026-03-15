local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteService = {}
RemoteService.Remotes = {}

local REMOTE_NAMES = {
	"TrainRequest",
	"RequestInitialData",
	"UIState",
	"HatchRequest",
	"EquipCharacterRequest",
	"UnequipCharacterRequest",
	"EquipBestRequest",
	"TeleportRequest",
	"UnlockWorldRequest",
	"ToggleSettingRequest",
	"Notify",
}

function RemoteService:Init()
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage

	for _, remoteName in ipairs(REMOTE_NAMES) do
		local remote = remotesFolder:FindFirstChild(remoteName) or Instance.new("RemoteEvent")
		remote.Name = remoteName
		remote.Parent = remotesFolder
		self.Remotes[remoteName] = remote
	end
end

function RemoteService:Get(name)
	return self.Remotes[name]
end

return RemoteService
