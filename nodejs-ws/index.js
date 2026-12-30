const app = require('express')()
const http = require('http').createServer(app)
const { Server } = require('socket.io')
const socketio = new Server(http, { allowEIO3: true })

app.get('/', (req, res) => {
    res.send("Node Server is running. Yay!!")
})

socketio.on('connection', (socket) => {
    socket.on('send_message', (data) => {
        socket.broadcast.emit('receive_message', data)
    })
})

const host = process.env.HOST || '127.0.0.1'
http.listen(Number(process.env.PORT || 3000), host, () => {
    console.log(`Listening on http://${host}:${http.address().port}`)
})
