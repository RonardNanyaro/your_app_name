import face_recognition
import numpy as np
import base64
import hashlib
from PIL import Image
import io
import logging
from django.utils import timezone

logger = logging.getLogger(__name__)

class BiometricService:
    @staticmethod
    def verify_face(employee, photo_base64):
        from ..views import verify_face
        return verify_face(employee, photo_base64)
    
    @staticmethod
    def verify_fingerprint(employee, fingerprint_data):
        from ..views import verify_fingerprint
        return verify_fingerprint(employee, fingerprint_data)
