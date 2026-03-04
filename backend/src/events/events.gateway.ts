import {
    WebSocketGateway,
    WebSocketServer,
    SubscribeMessage,
    MessageBody,
    ConnectedSocket,
    OnGatewayConnection,
    OnGatewayDisconnect,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';

@WebSocketGateway({
    cors: {
        origin: '*',
    },
})
export class EventsGateway implements OnGatewayConnection, OnGatewayDisconnect {
    @WebSocketServer()
    server: Server;

    handleConnection(client: Socket) {
        console.log(`Client connected: ${client.id}`);
    }

    handleDisconnect(client: Socket) {
        console.log(`Client disconnected: ${client.id}`);
    }

    @SubscribeMessage('joinRoom')
    handleJoinRoom(
        @MessageBody() data: { eventId: string; userId: string },
        @ConnectedSocket() client: Socket,
    ) {
        const room = `event_${data.eventId}`;
        client.join(room);
        console.log(`Client ${client.id} joined room ${room}`);
    }

    @SubscribeMessage('sendMessage')
    handleMessage(
        @MessageBody() data: { eventId: string; userId: string; username: string; message: string; },
        @ConnectedSocket() client: Socket,
    ) {
        const room = `event_${data.eventId}`;
        this.server.to(room).emit('newMessage', {
            userId: data.userId,
            username: data.username,
            message: data.message,
            timestamp: new Date().toISOString(),
        });
    }
}
