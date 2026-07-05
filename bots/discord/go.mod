module blitz-babel-discord

go 1.22

require github.com/bwmarrin/discordgo v0.28.1

require (
	github.com/gorilla/websocket v1.4.2 // indirect
	golang.org/x/crypto v0.0.0-20210421170649-83a5a9bb288b // indirect
	golang.org/x/sys v0.0.0-20201119102817-f84b799fce68 // indirect
)

replace golang.org/x/crypto => github.com/golang/crypto v0.0.0-20210421170649-83a5a9bb288b

replace golang.org/x/net => github.com/golang/net v0.0.0-20210226172049-e18ecbb05110

replace golang.org/x/sys => github.com/golang/sys v0.0.0-20201119102817-f84b799fce68

replace golang.org/x/term => github.com/golang/term v0.0.0-20201126162022-7de9c90e9dd1

replace golang.org/x/text => github.com/golang/text v0.3.3

replace golang.org/x/tools => github.com/golang/tools v0.0.0-20180917221912-90fa682c2a6e
