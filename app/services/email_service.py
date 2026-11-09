import os
import smtplib

from email.message import EmailMessage
from email.utils import formataddr

from app.core.config import settings


# =========================================================
# PASSWORD RESET EMAIL
# =========================================================

def send_password_reset_email(
    recipient_email: str,
    reset_link: str,
):
    """
    Sends password reset email to the user.
    Existing forgot-password functionality.
    """

    print("========================================")
    print("SENDING PASSWORD RESET EMAIL")
    print("Recipient :", recipient_email)
    print("========================================")

    message = EmailMessage()

    message["Subject"] = "Guardian AI - Password Reset"

    message["From"] = formataddr(
        (
            "Guardian AI",
            settings.SMTP_EMAIL,
        )
    )

    message["To"] = recipient_email

    body = f"""
Hello,

You requested to reset your Guardian AI password.

Please use the following link to reset your password:

{reset_link}

If you did not request a password reset, please ignore this email.

Regards,
Guardian AI
"""

    message.set_content(body)

    smtp = None

    try:

        smtp = smtplib.SMTP(
            settings.SMTP_HOST,
            settings.SMTP_PORT,
            timeout=30,
        )

        smtp.ehlo()

        smtp.starttls()

        smtp.ehlo()

        smtp.login(
            settings.SMTP_EMAIL,
            settings.SMTP_PASSWORD,
        )

        smtp.send_message(
            message
        )

        print("========================================")
        print("PASSWORD RESET EMAIL SENT")
        print("Recipient :", recipient_email)
        print("========================================")

        return True

    except Exception as e:

        print("========================================")
        print("PASSWORD RESET EMAIL FAILED")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        return False

    finally:

        if smtp:

            try:
                smtp.quit()

            except Exception:
                pass


# =========================================================
# INTRUDER ALERT EMAIL
# =========================================================

class EmailService:

    @staticmethod
    def send_intruder_alert(
        recipient_email: str,
        user_name: str,
        latitude: float,
        longitude: float,
        maps_url: str,
        intruder_image_path: str | None = None,
    ):

        print("========================================")
        print("SENDING INTRUDER ALERT EMAIL")
        print("Recipient :", recipient_email)
        print("User      :", user_name)
        print("Latitude  :", latitude)
        print("Longitude :", longitude)
        print("Maps URL  :", maps_url)
        print("========================================")

        # -----------------------------------------------------
        # Create email
        # -----------------------------------------------------

        message = EmailMessage()

        message["Subject"] = (
            "Guardian AI - Unknown Person Detected"
        )

        message["From"] = formataddr(
            (
                "Guardian AI",
                settings.SMTP_EMAIL,
            )
        )

        message["To"] = recipient_email

        # -----------------------------------------------------
        # Email body
        # -----------------------------------------------------

        body = f"""
Hello {user_name},

Guardian AI has detected an unknown person while
background monitoring was active.

INTRUDER ALERT
----------------------------------------

Location:
Latitude: {latitude}
Longitude: {longitude}

Google Maps:
{maps_url}

The captured intruder image is attached to this email.

Please check the image and location immediately.

Regards,
Guardian AI
"""

        message.set_content(
            body
        )

        # -----------------------------------------------------
        # Attach intruder image
        # -----------------------------------------------------

        if (
            intruder_image_path
            and os.path.exists(
                intruder_image_path
            )
        ):

            try:

                with open(
                    intruder_image_path,
                    "rb",
                ) as image_file:

                    image_data = image_file.read()

                message.add_attachment(
                    image_data,
                    maintype="image",
                    subtype="jpeg",
                    filename=os.path.basename(
                        intruder_image_path
                    ),
                )

                print(
                    "Intruder image attached to email."
                )

            except Exception as e:

                print(
                    "Unable to attach intruder image:",
                    e,
                )

        else:

            print(
                "Intruder image not available for attachment."
            )

        # -----------------------------------------------------
        # SMTP connection
        # -----------------------------------------------------

        smtp = None

        try:

            smtp = smtplib.SMTP(
                settings.SMTP_HOST,
                settings.SMTP_PORT,
                timeout=30,
            )

            smtp.ehlo()

            smtp.starttls()

            smtp.ehlo()

            smtp.login(
                settings.SMTP_EMAIL,
                settings.SMTP_PASSWORD,
            )

            smtp.send_message(
                message
            )

            print("========================================")
            print("INTRUDER ALERT EMAIL SENT SUCCESSFULLY")
            print("Recipient :", recipient_email)
            print("========================================")

            return True

        except Exception as e:

            print("========================================")
            print("INTRUDER ALERT EMAIL FAILED")
            print("Error Type :", type(e).__name__)
            print("Error      :", str(e))
            print("========================================")

            return False

        finally:

            if smtp:

                try:
                    smtp.quit()

                except Exception:
                    pass