# import google.generativeai as genai
# import os
#
# # Configuration
# GEMINI_API_KEY = "AIzaSyCRXDtDhcVOYxiG9_-qskzcIbma3KQZym0"
# genai.configure(api_key=GEMINI_API_KEY)
#
# def get_disease_summary_and_tips(diagnosis_name, confidence, affected_eye, other_details):
#     """
#     Generates a brief summary and care tips for the detected eye disease using Gemini API.
#     """
#     model = genai.GenerativeModel('gemini-2.5-flash')
#
#     prompt = f"""
#     Analyze the following eye disease detection result:
#     - Primary Diagnosis: {diagnosis_name}
#     - Confidence level: {confidence:.2f}%
#     - Affected Eye: {affected_eye}
#     - Detailed Predictions: {other_details}
#
#     Please provide the following in English:
#     1. A brief, easy-to-understand summary of the disease.
#     2. Essential care tips and precautions (enthokke karyangal sradhikkanam).
#     3. Recommendations for next steps.
#
#     The tone should be professional, empathetic, and clear for a non-medical person.
#     Use bullet points and clear headings.
#     """
#
#     try:
#         response = model.generate_content(prompt)
#         return response.text
#     except Exception as e:
#         return f"Error generating summary: {str(e)}"
#
# def get_normal_summary():
#     """Returns a general health tip for normal eyes."""
#     model = genai.GenerativeModel('gemini-2.5-flash')
#     prompt = "The patient's eye detection result is Normal. Provide 3-5 brief, essential tips for maintaining good eye health and preventing future issues. Professional and clear tone."
#
#     try:
#         response = model.generate_content(prompt)
#         return response.text
#     except Exception as e:
#         return f"Error generating health tips: {str(e)}"




import google.generativeai as genai
from PIL import Image

# Configuration
GEMINI_API_KEY = "AIzaSyCxrbepZrWJhMlz9nGRrjmznWliw8Bqj-4"
genai.configure(api_key=GEMINI_API_KEY)




def get_disease_summary_and_tips(diagnosis_name, confidence, affected_eye, other_details):
    """
    Generate very short summary (3–4 lines only)
    """
    model = genai.GenerativeModel('gemini-2.5-flash')

    prompt = f"""
    Eye disease result:
    - Disease: {diagnosis_name}
    - Confidence: {confidence:.2f}%
    - Affected Eye: {affected_eye}

    Give ONLY 3-4 short lines:
    - Simple explanation
    - Basic care tip
    - Next step

    Keep it very short and clear.
    """

    response = model.generate_content(prompt)
    return response.text


def get_normal_summary():
    """
    Generate short tips for normal eye (3–4 lines only)
    """
    model = genai.GenerativeModel('gemini-2.5-flash')

    prompt = """
    The eye result is normal.

    Give ONLY 3-4 short lines:
    - Eye care tips
    - Prevention advice

    Keep it simple and short.
    """

    response = model.generate_content(prompt)
    return response.text