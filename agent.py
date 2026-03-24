import os
import asyncio
from livekit.agents import AgentServer, JobContext, AgentSession, inference

# ✅ HARDCODE CONFIG (NO MORE TERMINAL ISSUES)
os.environ["LIVEKIT_URL"] = "wss://voice-bot-bidzzhur.livekit.cloud"
os.environ["LIVEKIT_API_KEY"] = "APIQzVMukGtbXeh"
os.environ["LIVEKIT_API_SECRET"] = "aTN1eKWNPx1EifDm6kMgBrzjRWRULVhS9SVbgWs6tEg"

server = AgentServer(port=8082)

@server.rtc_session()
async def entrypoint(ctx: JobContext):
    print("🔥 AGENT JOINED ROOM:", ctx.room.name)

    session = AgentSession(
        stt=inference.STT(model="deepgram/nova-2"),
        llm=inference.LLM(model="openai/gpt-4o-mini"),
        tts=inference.TTS(),
    )

    await session.start()

async def main():
    await server.run()

asyncio.run(main())