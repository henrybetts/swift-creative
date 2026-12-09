import Creative

App.run {
    let window = Window(title: "Shapes", size: Size2D(640, 480))

    let square = Rectangle2D(x: -50, y: -50, width: 100, height: 100)
    let shapes = MeshNode2D(mesh: square, material: ColorMaterial(color: .orange), position: Point2D(320, 240))
    shapes.addChild(MeshNode2D(
        mesh: square,
        material: ColorMaterial(color: Color(red: 0, green: 0.5, blue: 1, alpha: 0.5)),
        position: Point2D(50, 50),
        rotation: .degrees(45)))
    window.scene.rootNode.addChild(shapes)

    window.onDraw {
        shapes.rotation += .degrees(1)
    }

    window.onResize { size in
        shapes.position = Point2D(size / 2)
    }
}
