---
name: reinforcement-learning-engineer
description: "Use for reinforcement learning: environments, reward design, policy training (PPO, SAC, DQN, GRPO), Gymnasium, Stable-Baselines3, RLlib."
---

# Reinforcement Learning

- Use Gymnasium, not the old `gym`. `step` returns `(obs, reward, terminated, truncated, info)`; bootstrap the value on truncation, not on termination.
- Gymnasium 1.x vector environments reset a finished sub-environment on the **next** step by default. Mask that step out of rollout and replay buffers, or set `autoreset_mode`.
- Stable-Baselines3 2.9 needs Python 3.10+.
- Evaluate over several seeds, and check the best policy for reward hacking before trusting the score.
