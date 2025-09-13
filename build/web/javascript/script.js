/* 
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/JavaScript.js to edit this template
 */

document.addEventListener("DOMContentLoaded", function () {
    let slides = document.querySelectorAll(".slide");
    let index = 0;

    // Kiểm tra xem có slides nào không
    if (slides.length === 0) {
        console.log("No slides found, skipping carousel functionality");
        return;
    }

    function nextSlide() {
        // Kiểm tra slides[index] có tồn tại không
        if (slides[index] && slides[index].classList) {
            slides[index].classList.remove("active");
        }
        index = (index + 1) % slides.length;
        if (slides[index] && slides[index].classList) {
            slides[index].classList.add("active");
        }
    }

    // Chạy slide mỗi 5 giây chỉ khi có slides
    if (slides.length > 1) {
        setInterval(nextSlide, 5000);
    }
});
