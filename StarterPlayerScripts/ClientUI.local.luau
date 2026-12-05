--// Services
local RP = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

--// Player
local Player = Players.LocalPlayer
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local UIStarter = PlayerGui:WaitForChild("UIStarter")
local Interface = UIStarter.Interface

--// Remote
local RemoteFolder = RP:WaitForChild("Remote")
local Remote = RemoteFolder:WaitForChild("Send")
local SessionEnded = RemoteFolder:WaitForChild("SessionEnded")

Interface.TextButton.Activated:Connect(function()
	local BacktrackCap = tonumber(Interface.BacktrackCap.Text)
	local GenerationCap = tonumber(Interface.GenerationCap.Text)
	local RoomTarget = tonumber(Interface.RoomTarget.Text)
	local SeedPrompt = tonumber(Interface.SeedPrompt.Text)
	local MapPrompt = Interface.MapPrompt.Text
	
	local Success, Result = pcall(Remote.InvokeServer, Remote, {
		BacktrackCap = BacktrackCap,
		GenerationCap = GenerationCap,
		RoomTarget = RoomTarget,
		SeedPrompt = SeedPrompt,
		MapPrompt = MapPrompt
	})
	if not Success or Result == nil then print("Unsuccessful call") return end
	print("Call successful")
	if Result == true then
		Interface.TextButton.Text = "End Session"
	else
		Interface.TextButton.Text = "Start Session"
	end
end)

SessionEnded.OnClientEvent:Connect(function()
	Interface.TextButton.Text = "Start Session"
end)