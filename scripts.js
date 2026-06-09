// ========================
// CURSOR PERSONALIZADO
// ========================
const cursor = document.querySelector('.cursor')
const follower = document.querySelector('.cursor-follower')

let mouseX = 0, mouseY = 0
let followerX = 0, followerY = 0

document.addEventListener('mousemove', (e) => {
    mouseX = e.clientX
    mouseY = e.clientY
    cursor.style.left = mouseX + 'px'
    cursor.style.top = mouseY + 'px'
})

// El follower sigue con retraso suave
function animateFollower() {
    followerX += (mouseX - followerX) * 0.12
    followerY += (mouseY - followerY) * 0.12
    follower.style.left = followerX + 'px'
    follower.style.top = followerY + 'px'
    requestAnimationFrame(animateFollower)
}
animateFollower()

// Agrandar cursor al hover de elementos interactivos
document.querySelectorAll('a, button, .filtro, .product-card, .coctel-card').forEach(el => {
    el.addEventListener('mouseenter', () => {
        cursor.style.transform = 'translate(-50%,-50%) scale(2)'
        follower.style.transform = 'translate(-50%,-50%) scale(1.5)'
        follower.style.borderColor = 'rgba(201,168,76,0.8)'
    })
    el.addEventListener('mouseleave', () => {
        cursor.style.transform = 'translate(-50%,-50%) scale(1)'
        follower.style.transform = 'translate(-50%,-50%) scale(1)'
        follower.style.borderColor = 'rgba(201,168,76,0.5)'
    })
})

// ========================
// PARTÍCULAS EN CANVAS
// ========================
const canvas = document.getElementById('particles')
const ctx = canvas.getContext('2d')

canvas.width = window.innerWidth
canvas.height = window.innerHeight

window.addEventListener('resize', () => {
    canvas.width = window.innerWidth
    canvas.height = window.innerHeight
})

const particles = []
const NUM_PARTICLES = 60

for (let i = 0; i < NUM_PARTICLES; i++) {
    particles.push({
        x: Math.random() * canvas.width,
        y: Math.random() * canvas.height,
        r: Math.random() * 1.5 + 0.3,
        dx: (Math.random() - 0.5) * 0.4,
        dy: -Math.random() * 0.5 - 0.2,
        opacity: Math.random() * 0.5 + 0.1
    })
}

function drawParticles() {
    ctx.clearRect(0, 0, canvas.width, canvas.height)
    particles.forEach(p => {
        ctx.beginPath()
        ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2)
        ctx.fillStyle = `rgba(201,168,76,${p.opacity})`
        ctx.fill()

        p.x += p.dx
        p.y += p.dy

        if (p.y < -5) {
            p.y = canvas.height + 5
            p.x = Math.random() * canvas.width
        }
        if (p.x < 0 || p.x > canvas.width) p.dx *= -1
    })
    requestAnimationFrame(drawParticles)
}
drawParticles()

// ========================
// NAVBAR — scroll
// ========================
const navbar = document.getElementById('navbar')

window.addEventListener('scroll', () => {
    if (window.scrollY > 60) {
        navbar.classList.add('scrolled')
    } else {
        navbar.classList.remove('scrolled')
    }
})

// ========================
// MOBILE MENU
// ========================
const hamburger = document.getElementById('hamburger')
const mobileMenu = document.getElementById('mobileMenu')

hamburger.addEventListener('click', () => {
    mobileMenu.classList.toggle('open')
})

function closeMobile() {
    mobileMenu.classList.remove('open')
}

// ========================
// FILTROS DE CARTA
// ========================
const filtros = document.querySelectorAll('.filtro')
const cards = document.querySelectorAll('.product-card')

filtros.forEach(btn => {
    btn.addEventListener('click', () => {
        // Quitar activo de todos
        filtros.forEach(f => f.classList.remove('active'))
        // Poner activo en el clickeado
        btn.classList.add('active')

        const cat = btn.getAttribute('data-cat')

        cards.forEach(card => {
            if (cat === 'all' || card.getAttribute('data-cat') === cat) {
                card.classList.remove('hidden')
            } else {
                card.classList.add('hidden')
            }
        })
    })
})

// ========================
// EFECTO 3D EN CARDS (mouse)
// ========================
cards.forEach(card => {
    const inner = card.querySelector('.card-3d')

    card.addEventListener('mousemove', (e) => {
        const rect = card.getBoundingClientRect()
        const x = e.clientX - rect.left
        const y = e.clientY - rect.top
        const cx = rect.width / 2
        const cy = rect.height / 2
        const rotX = (y - cy) / cy * -8
        const rotY = (x - cx) / cx * 8

        inner.style.transform = `rotateX(${rotX}deg) rotateY(${rotY}deg) translateZ(10px)`
    })

    card.addEventListener('mouseleave', () => {
        inner.style.transform = 'rotateX(0) rotateY(0) translateZ(0)'
    })
})

// ========================
// SCROLL REVEAL
// ========================
const revealEls = document.querySelectorAll(
    '.product-card, .coctel-card, .contacto-card, .servicio-card, .perk, .badge'
)

revealEls.forEach(el => el.classList.add('reveal'))

const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry, i) => {
        if (entry.isIntersecting) {
            setTimeout(() => {
                entry.target.classList.add('visible')
            }, i * 60)
        }
    })
}, { threshold: 0.1 })

revealEls.forEach(el => observer.observe(el))

// ========================
// FORMULARIO RESERVAS
// ========================
const reservaForm = document.getElementById('reservaForm')
const modal = document.getElementById('modalConfirm')
const modalText = document.getElementById('modalText')

// Fecha mínima = hoy
const fechaInput = document.getElementById('rFecha')
const hoy = new Date().toISOString().split('T')[0]
fechaInput.min = hoy

reservaForm.addEventListener('submit', (e) => {
    e.preventDefault()

    const nombre   = document.getElementById('rNombre').value.trim()
    const tel      = document.getElementById('rTel').value.trim()
    const fecha    = document.getElementById('rFecha').value
    const hora     = document.getElementById('rHora').value
    const personas = document.getElementById('rPersonas').value
    const tipo     = document.getElementById('rTipo').value

    if (!nombre || !tel || !fecha || !hora || !personas) {
        alert('Por favor completa todos los campos obligatorios.')
        return
    }

    const tipoTexto = tipo || 'evento'
    modalText.textContent = `¡Gracias ${nombre}! Reserva para ${personas} personas el ${fecha} a las ${hora}. Te contactamos al ${tel} para confirmar.`
    modal.classList.add('open')
    reservaForm.reset()
})

function closeModal() {
    modal.classList.remove('open')
}

// Cerrar modal al hacer click afuera
modal.addEventListener('click', (e) => {
    if (e.target === modal) closeModal()
})

// ========================
// LINKS ACTIVOS EN NAVBAR
// ========================
const sections = document.querySelectorAll('section[id]')
const navLinks = document.querySelectorAll('.nav-links a')

window.addEventListener('scroll', () => {
    let current = ''
    sections.forEach(section => {
        if (window.scrollY >= section.offsetTop - 120) {
            current = section.getAttribute('id')
        }
    })
    navLinks.forEach(link => {
        link.style.color = ''
        if (link.getAttribute('href') === '#' + current) {
            link.style.color = '#c9a84c'
        }
    })
})