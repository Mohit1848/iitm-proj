"""Logging configuration"""
import logging
import os
import sys


def setup_logger(name: str = "plantwhisperer", level: int | None = None) -> logging.Logger:
    """
    Set up and return a configured logger.

    - Adds a StreamHandler to stdout with a concise, timestamped format.
    - Avoids adding multiple handlers if the logger is initialized more than once.
    - Allows level override via argument or LOG_LEVEL environment variable
      (DEBUG, INFO, WARNING, ERROR, CRITICAL).
    """
    logger = logging.getLogger(name)

    # Determine level: function arg > env var > default INFO
    if level is None:
        level_name = os.getenv("LOG_LEVEL", "INFO").upper()
        level = getattr(logging, level_name, logging.INFO)

    logger.setLevel(level)

    # Add handler only once to avoid duplicate logs
    if not logger.handlers:
        handler = logging.StreamHandler(sys.stdout)
        handler.setLevel(level)
        formatter = logging.Formatter(
            "%(asctime)s - %(name)s - %(levelname)s - %(message)s"
        )
        handler.setFormatter(formatter)
        logger.addHandler(handler)

    # Do not propagate to root to avoid duplicate messages from parent loggers
    logger.propagate = False
    return logger


# Module-level default logger
logger = setup_logger()
