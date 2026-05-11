import asyncio
import aiohttp
import logging
from aiogram import Bot, Dispatcher, types
from aiogram.filters import Command
from aiogram.fsm.context import FSMContext
from aiogram.fsm.storage.memory import MemoryStorage
import os

logging.basicConfig(level=logging.INFO)

BOT_TOKEN = os.getenv("BOT_TOKEN")
DEEPSEEK_KEY = os.getenv("DEEPSEEK_API_KEY")
DEEPSEEK_URL = "https://api.deepseek.com/v1/chat/completions"

bot = Bot(token=BOT_TOKEN)
dp = Dispatcher(storage=MemoryStorage())

@dp.message(Command("start"))
async def start(message: types.Message):
    await message.answer("Привет! Я бот на DeepSeek. Просто напиши вопрос.")

@dp.message()
async def ask(message: types.Message):
    await bot.send_chat_action(message.chat.id, "typing")
    
    payload = {
        "model": "deepseek-chat",
        "messages": [{"role": "user", "content": message.text}],
        "temperature": 0.7
    }
    headers = {
        "Authorization": f"Bearer {DEEPSEEK_KEY}",
        "Content-Type": "application/json"
    }
    
    async with aiohttp.ClientSession() as session:
        async with session.post(DEEPSEEK_URL, json=payload, headers=headers) as resp:
            result = await resp.json()
            answer = result["choices"][0]["message"]["content"]
            await message.answer(answer)

async def main():
    await bot.delete_webhook(drop_pending_updates=True)
    await dp.start_polling(bot)

if __name__ == "__main__":
    asyncio.run(main())
