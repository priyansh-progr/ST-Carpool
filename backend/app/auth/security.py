from passlib.context import CryptContext

# Centralized crypt context management
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


class SecurityUtils:
    @staticmethod
    def hash_password(password: str) -> str:
        """
        Generates a secure cryptographic hash from a plain password.
        """
        return pwd_context.hash(password)

    @staticmethod
    def verify_password(plain_password: str, hashed_password: str) -> bool:
        """
        Safely compares raw user input against the stored secure database hash.
        """
        return pwd_context.verify(plain_password, hashed_password)
